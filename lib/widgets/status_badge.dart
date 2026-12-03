import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../theme/app_palette.dart';

/// شارة عرض حالة الطلب (جديد / في الطريق / تم التوصيل) بمقاس موحّد وألوان متكيفة مع الثيم
class StatusBadge extends StatelessWidget {
  final OrderStatus status;
  final String label;

  const StatusBadge({
    super.key,
    required this.status,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = _resolveStyle(palette);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      width: 116,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.border, width: 1),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(style.icon, size: 14, color: style.foreground),
            const SizedBox(width: 5),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: style.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// تحديد ألوان وأيقونة الشارة بناءً على الحالة والثيم النشط
  _BadgeStyle _resolveStyle(AppPalette palette) {
    switch (status) {
      case OrderStatus.newOrder:
        return _BadgeStyle(
          background: palette.accent,
          border: palette.subtleBorder,
          foreground: palette.textPrimary,
          icon: Icons.fiber_new_rounded,
        );
      case OrderStatus.onTheWay:
        return _BadgeStyle(
          background: palette.primary.withAlpha(26),
          border: palette.primary.withAlpha(110),
          foreground: palette.primary,
          icon: Icons.local_shipping_rounded,
        );
      case OrderStatus.delivered:
        return _BadgeStyle(
          background: palette.primary,
          border: palette.primary,
          foreground: Colors.white,
          icon: Icons.check_circle_rounded,
        );
    }
  }
}

class _BadgeStyle {
  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;

  const _BadgeStyle({
    required this.background,
    required this.border,
    required this.foreground,
    required this.icon,
  });
}
