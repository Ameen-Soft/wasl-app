/// نموذج يمثل خطوة واحدة في مسار مراحل التوصيل (Timeline)
class TimelineStep {
  /// وصف المرحلة (مثل: استلمنا الطلب، خرج مع المندوب، تم التوصيل)
  final String step;

  /// وقت حدوث هذه المرحلة (قد يكون null إذا كان النص غير صالح)
  final DateTime? at;

  const TimelineStep({
    required this.step,
    this.at,
  });

  /// تحويل بيانات JSON إلى كائن TimelineStep مع حماية Null Safety
  factory TimelineStep.fromJson(Map<String, dynamic> json) {
    final rawAt = json['at']?.toString();
    return TimelineStep(
      step: json['step']?.toString() ?? '',
      at: rawAt != null ? DateTime.tryParse(rawAt) : null,
    );
  }
}
