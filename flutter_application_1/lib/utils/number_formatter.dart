// Helper functions สำหรับจัดการตัวเลข

/// แปลงค่าใดๆ เป็น double อย่างปลอดภัย
double toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

/// Format ตัวเลขเป็นรูปแบบเงิน (เช่น 1,234,567.89)
String formatNumber(dynamic number) {
  if (number == null) return '0.00';

  final value = toDouble(number);

  return value
      .toStringAsFixed(2)
      .replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]},',
      );
}
