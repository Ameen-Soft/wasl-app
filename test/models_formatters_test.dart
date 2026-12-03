import 'package:flutter_test/flutter_test.dart';
import 'package:wasl_app/models/order_item.dart';
import 'package:wasl_app/models/order_model.dart';
import 'package:wasl_app/models/timeline_step.dart';
import 'package:wasl_app/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await Formatters.init();
  });

  group('اختبار نماذج البيانات (Models)', () {
    test('تحويل طلب كامل مطابق لبنية wasl-orders.json', () {
      final json = {
        'id': 'W-1040',
        'customer': 'محمد الحميري',
        'phone': '+967771000000',
        'total': 36000,
        'currency': 'YER',
        'delivery_fee': 1500,
        'created_at': '2026-11-01T08:00:00+03:00',
        'status': 'new',
        'status_ar': 'جديد',
        'address': 'صنعاء، حدة',
        'items': [
          {'name': 'رز بسمتي 10 كيلو', 'qty': 1, 'price': 18000},
          {'name': 'زيت طبخ 1.8 لتر', 'qty': 2, 'price': 4200},
          {'name': 'معكرونة (6 حبات)', 'qty': 3, 'price': 2700},
        ],
        'timeline': [
          {'step': 'استلمنا الطلب', 'at': '2026-11-01T08:00:00+03:00'},
        ],
      };

      final order = OrderModel.fromJson(json);

      expect(order.id, 'W-1040');
      expect(order.customer, 'محمد الحميري');
      expect(order.phone, '+967771000000');
      expect(order.total, 36000);
      expect(order.currency, 'YER');
      expect(order.deliveryFee, 1500);
      expect(order.createdAt, isNotNull);
      expect(order.status, OrderStatus.newOrder);
      expect(order.statusAr, 'جديد');
      expect(order.address, 'صنعاء، حدة');
      expect(order.items.length, 3);
      expect(order.items.first.subtotal, 18000);
      expect(order.itemsSubtotal, 34500);
      expect(order.timeline.length, 1);
      expect(order.timeline.first.step, 'استلمنا الطلب');
    });

    test('حماية Null Safety عند غياب بعض الحقول أو وجود قيم فارغة', () {
      final order = OrderModel.fromJson(const {'status': 'on_the_way'});

      expect(order.id, '---');
      expect(order.customer, 'زبون وصّل');
      expect(order.total, 0.0);
      expect(order.currency, 'YER');
      expect(order.deliveryFee, 0.0);
      expect(order.createdAt, isNull);
      expect(order.status, OrderStatus.onTheWay);
      expect(order.statusAr, 'في الطريق');
      expect(order.address, 'غير محدد');
      expect(order.items, isEmpty);
      expect(order.timeline, isEmpty);
    });

    test('حماية OrderItem و TimelineStep عند القيم الناقصة', () {
      final item = OrderItem.fromJson(const {});
      final step = TimelineStep.fromJson(const {'at': 'not-a-date'});

      expect(item.name, 'صنف غير معروف');
      expect(item.qty, 0);
      expect(item.price, 0.0);
      expect(item.subtotal, 0.0);

      expect(step.step, '');
      expect(step.at, isNull);
    });
  });

  group('اختبار منسقات الأرقام والتاريخ (Formatters)', () {
    test('تنسيق العملة بالريال اليمني', () {
      expect(Formatters.formatCurrency(36000), '36,000 ر.ي');
      expect(Formatters.formatCurrency(1500, currency: 'YER'), '1,500 ر.ي');
      expect(Formatters.formatCurrency(0), '0 ر.ي');
    });

    test('تنسيق التاريخ والوقت بالعربي مع حماية null', () {
      final dt = DateTime(2026, 11, 1, 8, 5);
      final formattedDate = Formatters.formatDate(dt);
      final formattedTime = Formatters.formatTime(dt);
      final formattedDateTime = Formatters.formatDateTime(dt);

      expect(formattedDate, contains('2026'));
      expect(formattedDate, contains('نوفمبر'));
      expect(formattedTime, contains('8:05'));
      expect(formattedDateTime, '$formattedDate • $formattedTime');

      expect(Formatters.formatDate(null), 'غير محدد');
      expect(Formatters.formatTime(null), '--:--');
      expect(Formatters.formatDateTime(null), 'غير محدد');
    });
  });
}
