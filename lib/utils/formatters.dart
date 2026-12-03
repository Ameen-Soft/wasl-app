import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// أدوات تنسيق الأرقام والعملة والتواريخ باللغة العربية
class Formatters {
  Formatters._(); // منع إنشاء كائنات — تُستخدم الدوال مباشرة

  static bool _initialized = false;

  /// تهيئة بيانات اللغة العربية لحزمة intl (تُستدعى مرة واحدة عند بدء التطبيق)
  static Future<void> init() async {
    if (_initialized) return;
    await initializeDateFormatting('ar');
    _initialized = true;
  }

  /// تنسيق المبلغ المالي مع رمز العملة (مثال: 36,000 ر.ي)
  static String formatCurrency(num amount, {String currency = 'YER'}) {
    final numberFormat = NumberFormat('#,##0.##', 'en_US');
    final formattedAmount = numberFormat.format(amount);
    final symbol = currency.toUpperCase() == 'YER' ? 'ر.ي' : currency;
    return '$formattedAmount $symbol';
  }

  /// تنسيق التاريخ بالعربي (مثال: 1 نوفمبر 2026)
  static String formatDate(DateTime? date) {
    if (date == null) return 'غير محدد';
    final local = date.toLocal();
    try {
      return DateFormat('d MMMM y', 'ar').format(local);
    } catch (_) {
      return '${local.year}/${local.month}/${local.day}';
    }
  }

  /// تنسيق الوقت بالعربي بنظام 12 ساعة (مثال: 8:00 ص)
  static String formatTime(DateTime? date) {
    if (date == null) return '--:--';
    final local = date.toLocal();
    try {
      return DateFormat('h:mm a', 'ar').format(local);
    } catch (_) {
      final hour = local.hour.toString().padLeft(2, '0');
      final minute = local.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
  }

  /// تنسيق التاريخ والوقت معاً (مثال: 1 نوفمبر 2026 • 8:00 ص)
  static String formatDateTime(DateTime? date) {
    if (date == null) return 'غير محدد';
    return '${formatDate(date)} • ${formatTime(date)}';
  }
}
