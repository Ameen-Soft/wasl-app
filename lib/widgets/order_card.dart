import 'package:flutter/material.dart';

import '../models/order_model.dart';
import '../theme/app_palette.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

/// بطاقة عرض الطلب في الشاشة الأولى (رقم الطلب، التاريخ، المبلغ، الحالة)
class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        decoration: BoxDecoration(
          color: palette.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: palette.subtleBorder, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: palette.primary.withAlpha(24),
            highlightColor: palette.accent.withAlpha(80),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // الصف العلوي: رقم الطلب + شارة الحالة
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 20,
                            color: palette.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            order.id,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge(
                        status: order.status,
                        label: order.statusAr,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // التاريخ والوقت
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: palette.textPrimary.withAlpha(150),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          Formatters.formatDateTime(order.createdAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: palette.textPrimary.withAlpha(185),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Divider(
                    height: 22,
                    thickness: 1,
                    color: palette.subtleBorder.withAlpha(140),
                  ),

                  // الصف السفلي: المبلغ الإجمالي + مؤشر الانتقال للتفاصيل
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المبلغ الإجمالي',
                            style: TextStyle(
                              fontSize: 11,
                              color: palette.textPrimary.withAlpha(150),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Formatters.formatCurrency(
                              order.total,
                              currency: order.currency,
                            ),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            'التفاصيل',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: palette.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
