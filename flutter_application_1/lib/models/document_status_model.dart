class DocumentStatus {
  final String shopId;
  final String period; // 'daily' หรือ 'weekly'
  final DateTime uploadDate;
  final bool hasRevenue;
  final bool hasExpense;
  final bool hasProfit;
  final String? revenueFileName;
  final String? expenseFileName;
  final String? profitFileName;

  DocumentStatus({
    required this.shopId,
    required this.period,
    required this.uploadDate,
    required this.hasRevenue,
    required this.hasExpense,
    required this.hasProfit,
    this.revenueFileName,
    this.expenseFileName,
    this.profitFileName,
  });

  bool get isComplete => hasRevenue && hasExpense && hasProfit;
  
  int get completedCount {
    int count = 0;
    if (hasRevenue) count++;
    if (hasExpense) count++;
    if (hasProfit) count++;
    return count;
  }

  String get statusText {
    if (isComplete) return 'ครบถ้วน';
    return 'ไม่ครบ ($completedCount/3)';
  }

  factory DocumentStatus.fromJson(Map<String, dynamic> json) {
    return DocumentStatus(
      shopId: json['shop_id'] ?? '',
      period: json['period'] ?? 'daily',
      uploadDate: DateTime.parse(json['upload_date'] ?? DateTime.now().toIso8601String()),
      hasRevenue: json['has_revenue'] ?? false,
      hasExpense: json['has_expense'] ?? false,
      hasProfit: json['has_profit'] ?? false,
      revenueFileName: json['revenue_file_name'],
      expenseFileName: json['expense_file_name'],
      profitFileName: json['profit_file_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shop_id': shopId,
      'period': period,
      'upload_date': uploadDate.toIso8601String(),
      'has_revenue': hasRevenue,
      'has_expense': hasExpense,
      'has_profit': hasProfit,
      'revenue_file_name': revenueFileName,
      'expense_file_name': expenseFileName,
      'profit_file_name': profitFileName,
    };
  }
}
