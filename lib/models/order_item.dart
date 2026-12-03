/// نموذج يمثل صنفاً واحداً داخل الطلب (مثل: رز بسمتي 10 كيلو)
class OrderItem {
  /// اسم الصنف
  final String name;

  /// الكمية المطلوبة
  final int qty;

  /// سعر الوحدة الواحدة
  final double price;

  const OrderItem({
    required this.name,
    required this.qty,
    required this.price,
  });

  /// المجموع الفرعي للصنف (الكمية × السعر)
  double get subtotal => qty * price;

  /// تحويل بيانات JSON إلى كائن OrderItem مع حماية Null Safety
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      name: json['name']?.toString() ?? 'صنف غير معروف',
      qty: (json['qty'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
