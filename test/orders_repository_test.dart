import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasl_app/services/orders_repository.dart';

void main() {
  const sampleJson = '''
  {
    "orders": [
      {
        "id": "W-1040",
        "customer": "محمد الحميري",
        "phone": "+967771000000",
        "total": 36000,
        "currency": "YER",
        "delivery_fee": 1500,
        "created_at": "2026-11-01T08:00:00+03:00",
        "status": "new",
        "status_ar": "جديد",
        "address": "صنعاء، حدة",
        "items": [
          {"name": "رز بسمتي 10 كيلو", "qty": 1, "price": 18000}
        ],
        "timeline": [
          {"step": "استلمنا الطلب", "at": "2026-11-01T08:00:00+03:00"}
        ]
      }
    ]
  }
  ''';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('اختبار OrdersRepository والعمل بدون إنترنت', () {
    test('جلب البيانات بنجاح عبر الإنترنت وحفظها في الكاش', () async {
      final client = MockClient((request) async {
        expect(request.url.toString(), OrdersRepository.ordersUrl);
        return http.Response.bytes(
          utf8.encode(sampleJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = OrdersRepository(client: client);
      final result = await repo.fetchOrders();

      expect(result.isOffline, isFalse);
      expect(result.lastSyncedAt, isNotNull);
      expect(result.orders.length, 1);
      expect(result.orders.first.id, 'W-1040');
      expect(result.orders.first.customer, 'محمد الحميري');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(OrdersRepository.cachedOrdersKey), isNotNull);
      expect(prefs.getString(OrdersRepository.lastSyncedAtKey), isNotNull);
    });

    test('الرجوع للكاش عند انقطاع الشبكة مع isOffline = true', () async {
      final syncedAt = DateTime(2026, 11, 20, 14, 30);
      SharedPreferences.setMockInitialValues({
        OrdersRepository.cachedOrdersKey: sampleJson,
        OrdersRepository.lastSyncedAtKey: syncedAt.toIso8601String(),
      });

      final client = MockClient((request) async {
        throw Exception('No Internet');
      });

      final repo = OrdersRepository(client: client);
      final result = await repo.fetchOrders();

      expect(result.isOffline, isTrue);
      expect(result.lastSyncedAt, syncedAt);
      expect(result.orders.length, 1);
      expect(result.orders.first.id, 'W-1040');
    });

    test('عدم استبدال الكاش السليم إذا أعاد الخادم بيانات تالفة', () async {
      SharedPreferences.setMockInitialValues({
        OrdersRepository.cachedOrdersKey: sampleJson,
        OrdersRepository.lastSyncedAtKey: '2026-11-20T14:30:00.000',
      });

      final client = MockClient((request) async {
        return http.Response('<html>Error</html>', 200);
      });

      final repo = OrdersRepository(client: client);
      final result = await repo.fetchOrders();

      expect(result.isOffline, isTrue);
      expect(result.orders.length, 1);
      expect(result.orders.first.id, 'W-1040');
    });

    test('رمي رسالة خطأ عربية واضحة عند الفشل وعدم وجود كاش', () async {
      final client = MockClient((request) async {
        throw Exception('No Internet');
      });

      final repo = OrdersRepository(client: client);

      await expectLater(
        repo.fetchOrders(),
        throwsA(
          isA<OrdersException>().having(
            (e) => e.message,
            'message',
            contains('لا يوجد اتصال بالإنترنت'),
          ),
        ),
      );
    });
  });
}
