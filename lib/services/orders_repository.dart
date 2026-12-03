import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';

/// نتيجة جلب الطلبات: تحتوي على القائمة، وهل المصدر أوفلاين، ووقت آخر تحديث
class OrdersResult {
  final List<OrderModel> orders;
  final bool isOffline;
  final DateTime? lastSyncedAt;

  const OrdersResult({
    required this.orders,
    required this.isOffline,
    this.lastSyncedAt,
  });
}

/// استثناء مخصص يعرض رسالة خطأ عربية واضحة ومباشرة للمستخدم
class OrdersException implements Exception {
  final String message;

  const OrdersException(this.message);

  @override
  String toString() => message;
}

/// مستودع الطلبات — مسؤول عن جلب البيانات من الإنترنت والرجوع للكاش عند الانقطاع
class OrdersRepository {
  /// الرابط المباشر لملف الطلبات
  static const String ordersUrl =
      'https://wasl.ameen-dev.com/data/wasl-orders.json';

  /// مفاتيح التخزين المحلي في SharedPreferences
  static const String cachedOrdersKey = 'cached_orders_json';
  static const String lastSyncedAtKey = 'last_synced_at';

  /// مهلة الانتظار القصوى لطلب الشبكة
  static const Duration _requestTimeout = Duration(seconds: 8);

  final http.Client _client;

  OrdersRepository({http.Client? client}) : _client = client ?? http.Client();

  /// جلب الطلبات من الإنترنت مع حفظ الكاش والرجوع إليه تلقائياً عند الفشل
  Future<OrdersResult> fetchOrders() async {
    try {
      final response = await _client
          .get(Uri.parse(ordersUrl))
          .timeout(_requestTimeout);

      if (response.statusCode != 200) {
        throw OrdersException(
          'تعذر جلب الطلبات من الخادم (رمز الحالة: ${response.statusCode}).',
        );
      }

      // فك الترميز باستخدام UTF-8 لضمان سلامة النصوص العربية
      final rawJson = utf8.decode(response.bodyBytes);

      // تحليل البيانات أولاً للتأكد من صحتها قبل استبدال الكاش
      final orders = _parseOrders(rawJson);

      // حفظ النسخة الناجحة ووقت التحديث في التخزين المحلي
      final syncedAt = DateTime.now();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(cachedOrdersKey, rawJson);
      await prefs.setString(lastSyncedAtKey, syncedAt.toIso8601String());

      return OrdersResult(
        orders: orders,
        isOffline: false,
        lastSyncedAt: syncedAt,
      );
    } catch (_) {
      // عند أي فشل في الشبكة أو مهلة الانتظار: نحاول القراءة من الكاش المحلي
      return _loadFromCache();
    }
  }

  /// قراءة آخر قائمة محفوظة محلياً عند انقطاع الإنترنت
  Future<OrdersResult> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedJson = prefs.getString(cachedOrdersKey);

    if (cachedJson == null || cachedJson.trim().isEmpty) {
      throw const OrdersException(
        'لا يوجد اتصال بالإنترنت ولا توجد بيانات محفوظة مسبقاً.\n'
        'تأكد من اتصالك بالشبكة ثم حاول مرة أخرى.',
      );
    }

    try {
      final orders = _parseOrders(cachedJson);
      final rawSyncedAt = prefs.getString(lastSyncedAtKey);
      final lastSyncedAt =
          rawSyncedAt != null ? DateTime.tryParse(rawSyncedAt) : null;

      return OrdersResult(
        orders: orders,
        isOffline: true,
        lastSyncedAt: lastSyncedAt,
      );
    } catch (_) {
      throw const OrdersException(
        'تعذر قراءة البيانات المحفوظة. يرجى الاتصال بالإنترنت والمحاولة مجدداً.',
      );
    }
  }

  /// تحويل نص JSON إلى قائمة من OrderModel
  List<OrderModel> _parseOrders(String rawJson) {
    final decoded = jsonDecode(rawJson);
    final List<dynamic> rawList;

    if (decoded is Map<String, dynamic> && decoded['orders'] is List) {
      rawList = decoded['orders'] as List<dynamic>;
    } else if (decoded is List) {
      rawList = decoded;
    } else {
      throw const OrdersException('تنسيق بيانات الطلبات غير صالح.');
    }

    return rawList
        .whereType<Map>()
        .map((item) => OrderModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  /// إغلاق عميل HTTP عند عدم الحاجة إليه
  void dispose() => _client.close();
}
