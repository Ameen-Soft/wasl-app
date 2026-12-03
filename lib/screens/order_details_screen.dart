import 'package:flutter/material.dart';

import '../models/order_item.dart';
import '../models/order_model.dart';
import '../models/timeline_step.dart';
import '../theme/app_palette.dart';
import '../utils/formatters.dart';
import '../widgets/status_badge.dart';

/// الشاشة الثانية: عرض تفاصيل الطلب الكاملة (الملخص، العنوان، الأصناف، مراحل التوصيل)
class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الطلب'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _OrderSummaryCard(order: order),
            const SizedBox(height: 12),
            _AddressCard(address: order.address),
            const SizedBox(height: 12),
            _ItemsAndTotalsCard(order: order),
            const SizedBox(height: 12),
            _DeliveryTimelineCard(
              status: order.status,
              timeline: order.timeline,
            ),
          ],
        ),
      ),
    );
  }
}

/// بطاقة أساسية مشتركة تحافظ على تناسق التصميم والأنميشن في الشاشة
class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.cardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.subtleBorder, width: 1),
      ),
      child: child,
    );
  }
}

/// عنوان موحد لكل قسم مع أيقونة دائرية لطيفة
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _SectionHeader({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: palette.accent,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: palette.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// 1. بطاقة ملخص الطلب والحالة
class _OrderSummaryCard extends StatelessWidget {
  final OrderModel order;

  const _OrderSummaryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 22,
                    color: palette.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.id,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: palette.primary,
                    ),
                  ),
                ],
              ),
              StatusBadge(status: order.status, label: order.statusAr),
            ],
          ),
          const SizedBox(height: 14),
          _InfoLine(
            icon: Icons.person_outline_rounded,
            label: 'الزبون',
            value: order.customer,
          ),
          const SizedBox(height: 8),
          _InfoLine(
            icon: Icons.calendar_today_rounded,
            label: 'تاريخ الطلب',
            value: Formatters.formatDateTime(order.createdAt),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Icon(icon, size: 16, color: palette.textPrimary.withAlpha(155)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 13,
            color: palette.textPrimary.withAlpha(165),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

/// 2. بطاقة عنوان التوصيل
class _AddressCard extends StatelessWidget {
  final String address;

  const _AddressCard({required this.address});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            icon: Icons.location_on_rounded,
            title: 'عنوان التوصيل',
          ),
          const SizedBox(height: 12),
          Text(
            address,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.5,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 3. بطاقة قائمة الأصناف وملخص المبالغ ورسوم التوصيل
class _ItemsAndTotalsCard extends StatelessWidget {
  final OrderModel order;

  const _ItemsAndTotalsCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            icon: Icons.shopping_bag_rounded,
            title: 'الأصناف (${order.items.length})',
          ),
          const SizedBox(height: 14),
          if (order.items.isEmpty)
            Text(
              'لا توجد أصناف مسجلة في هذا الطلب',
              style: TextStyle(
                fontSize: 14,
                color: palette.textPrimary.withAlpha(160),
              ),
            )
          else
            ...List.generate(order.items.length, (index) {
              final item = order.items[index];
              final isLast = index == order.items.length - 1;
              return Column(
                children: [
                  _OrderItemRow(item: item, currency: order.currency),
                  if (!isLast)
                    Divider(
                      height: 20,
                      thickness: 1,
                      color: palette.subtleBorder.withAlpha(130),
                    ),
                ],
              );
            }),
          Divider(
            height: 26,
            thickness: 1.2,
            color: palette.subtleBorder,
          ),
          _TotalRow(
            label: 'المجموع الفرعي',
            value: Formatters.formatCurrency(
              order.itemsSubtotal,
              currency: order.currency,
            ),
          ),
          const SizedBox(height: 8),
          _TotalRow(
            label: 'رسوم التوصيل',
            value: Formatters.formatCurrency(
              order.deliveryFee,
              currency: order.currency,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الإجمالي الكلي',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  Formatters.formatCurrency(
                    order.total,
                    currency: order.currency,
                  ),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: palette.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  final OrderItem item;
  final String currency;

  const _OrderItemRow({
    required this.item,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'الكمية: ${item.qty} × ${Formatters.formatCurrency(item.price, currency: currency)}',
                style: TextStyle(
                  fontSize: 12,
                  color: palette.textPrimary.withAlpha(165),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          Formatters.formatCurrency(item.subtotal, currency: currency),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;

  const _TotalRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: palette.textPrimary.withAlpha(185),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// 4. بطاقة مسار مراحل التوصيل الزمني (Timeline)
class _DeliveryTimelineCard extends StatelessWidget {
  final OrderStatus status;
  final List<TimelineStep> timeline;

  const _DeliveryTimelineCard({
    required this.status,
    required this.timeline,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader(
            icon: Icons.timeline_rounded,
            title: 'مراحل التوصيل',
          ),
          const SizedBox(height: 16),
          if (timeline.isEmpty)
            Text(
              'لا توجد مراحل مسجلة حتى الآن',
              style: TextStyle(
                fontSize: 14,
                color: palette.textPrimary.withAlpha(160),
              ),
            )
          else
            ...List.generate(timeline.length, (index) {
              final step = timeline[index];
              final isLast = index == timeline.length - 1;
              return _TimelineTile(
                step: step,
                isLast: isLast,
                isDeliveredFinal: isLast && status == OrderStatus.delivered,
              );
            }),
        ],
      ),
    );
  }
}

class _TimelineTile extends StatelessWidget {
  final TimelineStep step;
  final bool isLast;
  final bool isDeliveredFinal;

  const _TimelineTile({
    required this.step,
    required this.isLast,
    required this.isDeliveredFinal,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // عمود النقطة والخط العمودي المترابط
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: isLast ? palette.primary : palette.accent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: palette.primary,
                      width: isLast ? 0 : 1.5,
                    ),
                  ),
                  child: Icon(
                    isDeliveredFinal
                        ? Icons.check_rounded
                        : (isLast
                            ? Icons.radio_button_checked_rounded
                            : Icons.check_rounded),
                    size: 14,
                    color: isLast ? Colors.white : palette.primary,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: palette.primary.withAlpha(90),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // محتوى الخطوة ووقتها
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 2 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.step,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isLast ? FontWeight.w700 : FontWeight.w600,
                      color: isLast ? palette.primary : palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatDateTime(step.at),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: palette.textPrimary.withAlpha(165),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
