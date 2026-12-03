import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wasl_app/models/order_model.dart';
import 'package:wasl_app/theme/app_themes.dart';
import 'package:wasl_app/utils/formatters.dart';
import 'package:wasl_app/widgets/offline_banner.dart';
import 'package:wasl_app/widgets/order_card.dart';
import 'package:wasl_app/widgets/state_views.dart';
import 'package:wasl_app/widgets/status_badge.dart';

Widget _wrapForTest(Widget child) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppThemes.wasl,
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await Formatters.init();
  });

  group('اختبار مكونات الواجهة (Phase 5 Widgets)', () {
    testWidgets('StatusBadge يعرض النص الصحيح لجميع الحالات', (tester) async {
      await tester.pumpWidget(_wrapForTest(
        const Column(
          children: [
            StatusBadge(status: OrderStatus.newOrder, label: 'جديد'),
            StatusBadge(status: OrderStatus.onTheWay, label: 'في الطريق'),
            StatusBadge(status: OrderStatus.delivered, label: 'تم التوصيل'),
          ],
        ),
      ));

      expect(find.text('جديد'), findsOneWidget);
      expect(find.text('في الطريق'), findsOneWidget);
      expect(find.text('تم التوصيل'), findsOneWidget);
    });

    testWidgets('OfflineBanner يظهر عند انقطاع النت ويختفي عند الاتصال',
        (tester) async {
      await tester.pumpWidget(_wrapForTest(
        OfflineBanner(
          isOffline: true,
          lastSyncedAt: DateTime(2026, 11, 20, 10, 30),
        ),
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('أنت تشاهد آخر قائمة محفوظة — البيانات غير محدثة'),
        findsOneWidget,
      );
      expect(find.textContaining('آخر تحديث:'), findsOneWidget);

      await tester.pumpWidget(_wrapForTest(
        const OfflineBanner(isOffline: false),
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('أنت تشاهد آخر قائمة محفوظة — البيانات غير محدثة'),
        findsNothing,
      );
    });

    testWidgets('OrderCard يعرض بيانات الطلب ويستجيب للضغط', (tester) async {
      var tapped = false;
      final order = OrderModel.fromJson(const {
        'id': 'W-1040',
        'total': 36000,
        'currency': 'YER',
        'created_at': '2026-11-01T08:00:00+03:00',
        'status': 'new',
        'status_ar': 'جديد',
      });

      await tester.pumpWidget(_wrapForTest(
        OrderCard(order: order, onTap: () => tapped = true),
      ));

      expect(find.text('W-1040'), findsOneWidget);
      expect(find.text('جديد'), findsOneWidget);
      expect(find.text('36,000 ر.ي'), findsOneWidget);

      await tester.tap(find.byType(OrderCard));
      expect(tapped, isTrue);
    });

    testWidgets('ErrorStateView يعرض الرسالة ويفعّل زر إعادة المحاولة',
        (tester) async {
      var retried = false;

      await tester.pumpWidget(_wrapForTest(
        ErrorStateView(
          message: 'لا يوجد اتصال بالإنترنت',
          onRetry: () => retried = true,
        ),
      ));

      expect(find.text('تعذر تحميل الطلبات'), findsOneWidget);
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      expect(retried, isTrue);
    });

    testWidgets('LoadingStateView يعرض مؤشر التحميل والرسالة', (tester) async {
      await tester.pumpWidget(_wrapForTest(const LoadingStateView()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('جاري تحميل طلباتك...'), findsOneWidget);
    });
  });
}
