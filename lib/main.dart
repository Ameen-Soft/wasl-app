import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/orders_list_screen.dart';
import 'theme/theme_controller.dart';
import 'utils/formatters.dart';

/// متحكم الثيم — كائن واحد مشترك في كل التطبيق
final themeController = ThemeController();

/// نقطة التشغيل الرئيسية للتطبيق
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة بيانات اللغة العربية للتواريخ والأرقام
  await Formatters.init();

  // تحميل الثيم المحفوظ قبل عرض الواجهة
  await themeController.loadSavedTheme();

  runApp(const WaslApp());
}

/// الودجت الجذرية للتطبيق — تهيئة اللغة العربية واتجاه RTL والثيم المتحرّك
class WaslApp extends StatelessWidget {
  const WaslApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder يعيد بناء الواجهة عند تغيّر الثيم
    return ValueListenableBuilder(
      valueListenable: themeController,
      builder: (context, _, child) {
        return MaterialApp(
          // عنوان التطبيق
          title: 'وين طلبي؟ — وصّل',
          debugShowCheckedModeBanner: false,

          // --- الثيم مع أنميشن التحول الناعم ---
          theme: themeController.currentThemeData,
          themeAnimationDuration: const Duration(milliseconds: 350),
          themeAnimationCurve: Curves.easeInOutCubic,

          // --- إعداد اللغة العربية واتجاه RTL ---
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          // الشاشة الأولى الفعلية للتطبيق
          home: OrdersListScreen(themeController: themeController),
        );
      },
    );
  }
}
