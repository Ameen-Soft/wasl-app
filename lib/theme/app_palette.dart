import 'package:flutter/material.dart';

/// ألوان التطبيق المخصصة — تُستخدم عبر ThemeExtension
/// لكي تنتقل الألوان بتدرج ناعم عند تبديل الثيم (بفضل دالة lerp)
class AppPalette extends ThemeExtension<AppPalette> {
  /// اللون الأساسي (أيقونات، أزرار، رقم الطلب، حالة "تم التوصيل")
  final Color primary;

  /// خلفية الشاشات الرئيسية
  final Color background;

  /// لون التمييز والحدود (شارات، حالة "جديد")
  final Color accent;

  /// لون النصوص الرئيسية والعناوين
  final Color textPrimary;

  /// خلفية البطاقات والصناديق
  final Color cardSurface;

  /// لون الحدود الناعمة (لفصل البطاقات)
  final Color subtleBorder;

  const AppPalette({
    required this.primary,
    required this.background,
    required this.accent,
    required this.textPrimary,
    required this.cardSurface,
    required this.subtleBorder,
  });

  /// نسخة معدّلة — تستبدل فقط الألوان المُمررة وتُبقي الباقي كما هو
  @override
  AppPalette copyWith({
    Color? primary,
    Color? background,
    Color? accent,
    Color? textPrimary,
    Color? cardSurface,
    Color? subtleBorder,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      background: background ?? this.background,
      accent: accent ?? this.accent,
      textPrimary: textPrimary ?? this.textPrimary,
      cardSurface: cardSurface ?? this.cardSurface,
      subtleBorder: subtleBorder ?? this.subtleBorder,
    );
  }

  /// دالة الانتقال التدريجي بين ثيمين — هي السر وراء الأنميشن السلس
  /// t = 0.0 يعني الثيم الحالي، t = 1.0 يعني الثيم الجديد
  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      background: Color.lerp(background, other.background, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
    );
  }

  // ─── ثيم «وصّل» الدافئ (الافتراضي) ───
  static const wasl = AppPalette(
    primary: Color(0xFF1D4533),     // أخضر داكن
    background: Color(0xFFF7EAE0),  // كريمي دافئ
    accent: Color(0xFFF9D2BA),      // خوخي ناعم
    textPrimary: Color(0xFF5E3122), // بني داكن
    cardSurface: Color(0xFFFFFAF5), // أبيض كريمي
    subtleBorder: Color(0xFFF9D2BA), // نفس الخوخي للحدود
  );

  // ─── ثيم «إيفان كود» العصري ───
  static const evanCode = AppPalette(
    primary: Color(0xFF3C7A0B),     // أخضر إيفان كود
    background: Color(0xFFFFFFFF),  // أبيض نقي
    accent: Color(0xFFEEF6E3),      // أخضر فاتح ناعم
    textPrimary: Color(0xFF10201A), // أسود مائل للأخضر
    cardSurface: Color(0xFFFFFFFF), // أبيض نقي
    subtleBorder: Color(0xFFD6E7C3), // حدود ناعمة خضراء
  );
}

/// دالة مساعدة للوصول السريع للألوان من أي مكان في التطبيق
/// مثال الاستخدام: final palette = context.palette;
extension AppPaletteExtension on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.wasl;
}
