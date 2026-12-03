import 'order_item.dart';
import 'timeline_step.dart';

/// حالات الطلب المتوقعة من النظام
enum OrderStatus {
  newOrder,
  onTheWay,
  delivered;

  /// تحويل نص الحالة القادم من JSON ("new", "on_the_way", "delivered") إلى Enum
  static OrderStatus fromString(String? value) {
    switch (value) {
      case 'on_the_way':
        return OrderStatus.onTheWay;
      case 'delivered':
        return OrderStatus.delivered;
      case 'new':
      default:
        return OrderStatus.newOrder;
    }
  }

  /// النص العربي الافتراضي لكل حالة عند غياب status_ar
  String get defaultLabelAr {
    switch (this) {
      case OrderStatus.newOrder:
        return 'جديد';
      case OrderStatus.onTheWay:
        return 'في الطريق';
      case OrderStatus.delivered:
        return 'تم التوصيل';
    }
  }
}

/// نموذج يمثل طلباً كاملاً بكل بياناته وأصنافه ومراحل توصيله
class OrderModel {
  final String id;
  final String customer;
  final String phone;
  final double total;
  final String currency;
  final double deliveryFee;
  final DateTime? createdAt;
  final OrderStatus status;
  final String statusAr;
  final String address;
  final List<OrderItem> items;
  final List<TimelineStep> timeline;

  const OrderModel({
    required this.id,
    required this.customer,
    required this.phone,
    required this.total,
    required this.currency,
    required this.deliveryFee,
    required this.createdAt,
    required this.status,
    required this.statusAr,
    required this.address,
    required this.items,
    required this.timeline,
  });

  /// مجموع أسعار الأصناف فقط (قبل إضافة رسوم التوصيل)
  double get itemsSubtotal =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);

  /// تحويل بيانات JSON إلى كائن OrderModel مع حماية كاملة من القيم الفارغة
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final parsedStatus = OrderStatus.fromString(json['status']?.toString());
    final rawStatusAr = json['status_ar']?.toString().trim();
    final rawCreatedAt = json['created_at']?.toString();

    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map>()
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <OrderItem>[];

    final rawTimeline = json['timeline'];
    final parsedTimeline = rawTimeline is List
        ? rawTimeline
            .whereType<Map>()
            .map((e) => TimelineStep.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <TimelineStep>[];

    return OrderModel(
      id: json['id']?.toString() ?? '---',
      customer: json['customer']?.toString() ?? 'زبون وصّل',
      phone: json['phone']?.toString() ?? '',
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency']?.toString() ?? 'YER',
      deliveryFee: (json['delivery_fee'] as num?)?.toDouble() ?? 0.0,
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
      status: parsedStatus,
      statusAr: (rawStatusAr != null && rawStatusAr.isNotEmpty)
          ? rawStatusAr
          : parsedStatus.defaultLabelAr,
      address: json['address']?.toString() ?? 'غير محدد',
      items: parsedItems,
      timeline: parsedTimeline,
    );
  }
}
