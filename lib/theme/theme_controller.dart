import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_themes.dart';

/// أنواع الثيمات المتاحة
enum AppThemeType { wasl, evanCode }

/// متحكم الثيم — يحفظ اختيار المستخدم ويُعلم الواجهة عند التغيير
/// يستخدم ValueNotifier لأنه بسيط ومدمج في Flutter بدون مكتبات خارجية
class ThemeController extends ValueNotifier<AppThemeType> {
  /// مفتاح التخزين في SharedPreferences
  static const _storageKey = 'app_theme';

  ThemeController() : super(AppThemeType.wasl);

  /// تحميل الثيم المحفوظ من التخزين المحلي عند فتح التطبيق
  Future<void> loadSavedTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_storageKey);
    if (savedTheme == AppThemeType.evanCode.name) {
      value = AppThemeType.evanCode;
    }
    // إذا لم يكن محفوظاً، يبقى الافتراضي (wasl)
  }

  /// التبديل بين الثيمين وحفظ الاختيار
  Future<void> toggleTheme() async {
    // تبديل القيمة
    value = value == AppThemeType.wasl
        ? AppThemeType.evanCode
        : AppThemeType.wasl;

    // حفظ الاختيار الجديد
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, value.name);
  }

  /// هل الثيم الحالي هو ثيم وصّل؟
  bool get isWasl => value == AppThemeType.wasl;

  /// الحصول على ThemeData الحالي
  ThemeData get currentThemeData =>
      isWasl ? AppThemes.wasl : AppThemes.evanCode;
}
