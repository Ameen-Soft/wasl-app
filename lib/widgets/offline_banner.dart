import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../utils/formatters.dart';

/// شريط تنبيه متحرك يظهر أعلى القائمة عند عرض البيانات من الكاش بدون إنترنت
class OfflineBanner extends StatelessWidget {
  final bool isOffline;
  final DateTime? lastSyncedAt;

  const OfflineBanner({
    super.key,
    required this.isOffline,
    this.lastSyncedAt,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AnimatedSize(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: isOffline
            ? Padding(
                key: const ValueKey('offline_banner_visible'),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeInOutCubic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: palette.subtleBorder, width: 1.2),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: palette.primary.withAlpha(24),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.cloud_off_rounded,
                          size: 20,
                          color: palette.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أنت تشاهد آخر قائمة محفوظة — البيانات غير محدثة',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'آخر تحديث: ${Formatters.formatDateTime(lastSyncedAt)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: palette.textPrimary.withAlpha(180),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : const SizedBox.shrink(key: ValueKey('offline_banner_hidden')),
      ),
    );
  }
}
