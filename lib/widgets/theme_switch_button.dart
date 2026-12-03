import 'package:flutter/material.dart';
import '../theme/app_palette.dart';
import '../theme/theme_controller.dart';

/// سويتش تبديل الثيم — كبسولة أنيقة بأنميشن انزلاق ودوران ناعم
class ThemeSwitchButton extends StatelessWidget {
  final ThemeController controller;

  const ThemeSwitchButton({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeType>(
      valueListenable: controller,
      builder: (context, themeType, _) {
        final palette = context.palette;
        final isWasl = themeType == AppThemeType.wasl;

        return Tooltip(
          message: isWasl
              ? 'الثيم النشط: وصّل — اضغط للتبديل لإيفان'
              : 'الثيم النشط: إيفان — اضغط للتبديل لوصّل',
          child: GestureDetector(
            onTap: controller.toggleTheme,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOutCubic,
              width: 100,
              height: 40,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: palette.accent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: palette.subtleBorder, width: 1),
              ),
              child: Stack(
                children: [
                  // ─── النص المختصر على كل طرف ───
                  Positioned.fill(
                    child: Row(
                      children: [
                        // نص "وصّل" على اليمين (في RTL)
                        Expanded(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 250),
                            opacity: isWasl ? 0.0 : 1.0,
                            child: Center(
                              child: Text(
                                'وصّل',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary.withAlpha(160),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // نص "إيفان" على اليسار (في RTL)
                        Expanded(
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 250),
                            opacity: isWasl ? 1.0 : 0.0,
                            child: Center(
                              child: Text(
                                'إيفان',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: palette.textPrimary.withAlpha(160),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ─── المؤشر المنزلق مع الأيقونة ───
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOutCubic,
                    // في RTL: start = يمين، end = يسار
                    alignment: isWasl
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: palette.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: palette.primary.withAlpha(60),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, animation) {
                          // دوران + تكبير عند تبديل الأيقونة
                          return RotationTransition(
                            turns: Tween(begin: 0.5, end: 1.0)
                                .animate(animation),
                            child: ScaleTransition(
                              scale: animation,
                              child: child,
                            ),
                          );
                        },
                        child: Icon(
                          isWasl
                              ? Icons.local_shipping_rounded
                              : Icons.code_rounded,
                          key: ValueKey(isWasl),
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
