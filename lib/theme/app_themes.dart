import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_palette.dart';

/// تعريف ThemeData الكامل لكل ثيم مع ربط AppPalette كـ extension
class AppThemes {
  AppThemes._(); // منع إنشاء كائن — نستخدم الدوال مباشرة

  // ─── ثيم «وصّل» الدافئ ───
  static ThemeData get wasl => _buildTheme(AppPalette.wasl);

  // ─── ثيم «إيفان كود» العصري ───
  static ThemeData get evanCode => _buildTheme(AppPalette.evanCode);

  /// بناء ThemeData كامل من AppPalette
  static ThemeData _buildTheme(AppPalette palette) {
    // الخط العربي الأساسي
    final textTheme = GoogleFonts.ibmPlexSansArabicTextTheme(
      ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,

      // ربط ألوان Material بألوان الـ palette
      colorScheme: ColorScheme.light(
        primary: palette.primary,
        onPrimary: Colors.white,
        surface: palette.background,
        onSurface: palette.textPrimary,
        secondary: palette.accent,
        onSecondary: palette.textPrimary,
        outline: palette.subtleBorder,
      ),

      // خلفية Scaffold
      scaffoldBackgroundColor: palette.background,

      // شريط التطبيق العلوي
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: GoogleFonts.ibmPlexSansArabic(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
      ),

      // البطاقات
      cardTheme: CardThemeData(
        color: palette.cardSurface,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.subtleBorder, width: 1),
        ),
      ),

      // النصوص
      textTheme: textTheme.copyWith(
        // عنوان كبير
        titleLarge: textTheme.titleLarge?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        // عنوان متوسط
        titleMedium: textTheme.titleMedium?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        // نص أساسي
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: palette.textPrimary,
        ),
        // نص فرعي
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: palette.textPrimary.withAlpha(180),
        ),
        // نص صغير
        bodySmall: textTheme.bodySmall?.copyWith(
          color: palette.textPrimary.withAlpha(140),
        ),
      ),

      // مؤشر التحديث (Pull-to-Refresh)
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
      ),

      // ربط الألوان المخصصة كـ ThemeExtension
      extensions: [palette],
    );
  }
}
