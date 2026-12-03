import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wasl_app/screens/order_details_screen.dart';
import 'package:wasl_app/screens/orders_list_screen.dart';
import 'package:wasl_app/services/orders_repository.dart';
import 'package:wasl_app/theme/theme_controller.dart';
import 'package:wasl_app/utils/formatters.dart';
import 'package:wasl_app/widgets/order_card.dart';

const _sampleOrdersJson = '''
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
        {"name": "رز بسمتي 10 كيلو", "qty": 1, "price": 18000},
        {"name": "زيت طبخ 1.8 لتر", "qty": 2, "price": 4200}
      ],
      "timeline": [
        {"step": "استلمنا الطلب", "at": "2026-11-01T08:00:00+03:00"},
        {"step": "خرج مع المندوب", "at": "2026-11-01T09:00:00+03:00"}
      ]
    }
  ]
}
''';

Widget _buildApp({
  required ThemeController controller,
  required OrdersRepository repository,
}) {
  return ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, _, child) => MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: controller.currentThemeData,
      home: OrdersListScreen(
        themeController: controller,
        repository: repository,
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await Formatters.init();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('اختبار شاشتي التطبيق (Phase 6 Screens)', () {
    testWidgets('عرض حالة التحميل ثم عرض القائمة والانتقال لشاشة التفاصيل',
        (tester) async {
      final completer = Completer<http.Response>();
      final client = MockClient((_) => completer.future);
      final repo = OrdersRepository(client: client);
      final controller = ThemeController();

      await tester.pumpWidget(_buildApp(controller: controller, repository: repo));

      // حالة التحميل الأولى
      expect(find.text('جاري تحميل طلباتك...'), findsOneWidget);

      // إتمام استجابة الشبكة
      completer.complete(
        http.Response.bytes(
          utf8.encode(_sampleOrdersJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );
      await tester.pumpAndSettle();

      // الشاشة الأولى جاهزة
      expect(find.text('وين طلبي؟'), findsOneWidget);
      expect(find.text('طلباتك (1)'), findsOneWidget);
      expect(find.text('W-1040'), findsOneWidget);
      expect(find.text('36,000 ر.ي'), findsOneWidget);

      // الضغط على البطاقة للانتقال إلى شاشة التفاصيل
      await tester.tap(find.byType(OrderCard));
      await tester.pumpAndSettle();

      expect(find.byType(OrderDetailsScreen), findsOneWidget);
      expect(find.text('تفاصيل الطلب'), findsOneWidget);
      expect(find.text('صنعاء، حدة'), findsOneWidget);
      expect(find.text('رز بسمتي 10 كيلو'), findsOneWidget);
      expect(find.text('زيت طبخ 1.8 لتر'), findsOneWidget);
      expect(find.text('1,500 ر.ي'), findsOneWidget);
      expect(find.text('استلمنا الطلب'), findsOneWidget);
      expect(find.text('خرج مع المندوب'), findsOneWidget);
    });

    testWidgets('وضع الأوفلاين يعرض الشريط التنبيهي وSnackBar عند السحب للتحديث',
        (tester) async {
      SharedPreferences.setMockInitialValues({
        OrdersRepository.cachedOrdersKey: _sampleOrdersJson,
        OrdersRepository.lastSyncedAtKey: '2026-11-20T12:00:00.000',
      });

      final client = MockClient((_) async => throw Exception('Offline'));
      final repo = OrdersRepository(client: client);
      final controller = ThemeController();

      await tester.pumpWidget(_buildApp(controller: controller, repository: repo));
      await tester.pumpAndSettle();

      expect(
        find.text('أنت تشاهد آخر قائمة محفوظة — البيانات غير محدثة'),
        findsOneWidget,
      );
      expect(find.text('W-1040'), findsOneWidget);

      // السحب للتحديث في وضع عدم الاتصال
      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(
        find.text('تعذر الاتصال بالإنترنت — يتم عرض آخر بيانات محفوظة'),
        findsOneWidget,
      );
    });

    testWidgets('حالة الخطأ مع إعادة المحاولة عند عدم وجود كاش ثم نجاح الجلب',
        (tester) async {
      var shouldFail = true;
      final client = MockClient((_) async {
        if (shouldFail) {
          throw Exception('No Internet');
        }
        return http.Response.bytes(
          utf8.encode(_sampleOrdersJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final repo = OrdersRepository(client: client);
      final controller = ThemeController();

      await tester.pumpWidget(_buildApp(controller: controller, repository: repo));
      await tester.pumpAndSettle();

      expect(find.text('تعذر تحميل الطلبات'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      // نجاح الشبكة عند إعادة المحاولة
      shouldFail = false;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.text('W-1040'), findsOneWidget);
      expect(find.text('تعذر تحميل الطلبات'), findsNothing);
    });

    testWidgets('سويتش تبديل الثيم يبدّل بين ثيم وصّل وثيم إيفان كود',
        (tester) async {
      final client = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(_sampleOrdersJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final repo = OrdersRepository(client: client);
      final controller = ThemeController();

      await tester.pumpWidget(_buildApp(controller: controller, repository: repo));
      await tester.pumpAndSettle();

      expect(controller.isWasl, isTrue);

      await tester.tap(find.text('إيفان'));
      await tester.pumpAndSettle();

      expect(controller.isWasl, isFalse);
    });
  });
}
