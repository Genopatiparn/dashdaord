class DashboardSummary {
  final String date;
  final int totalShops;
  final double totalDailyRevenue;
  final double totalDailyExpense;
  final double totalDailyProfit;
  final int totalDailyTransactions;
  final String overallProfitMargin;
  final List<DailyShopData> shops;

  DashboardSummary({
    required this.date,
    required this.totalShops,
    required this.totalDailyRevenue,
    required this.totalDailyExpense,
    required this.totalDailyProfit,
    required this.totalDailyTransactions,
    required this.overallProfitMargin,
    required this.shops,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;

    final shopsList = data['shops'] as List? ?? [];
    final shops =
        shopsList.map((shop) => DailyShopData.fromJson(shop)).toList();

    return DashboardSummary(
      date: data['date'] ?? '',
      totalShops: data['total_shops'] ?? 0,
      totalDailyRevenue: (data['total_daily_revenue'] ?? 0).toDouble(),
      totalDailyExpense: (data['total_daily_expense'] ?? 0).toDouble(),
      totalDailyProfit: (data['total_daily_profit'] ?? 0).toDouble(),
      totalDailyTransactions: data['total_daily_transactions'] ?? 0,
      overallProfitMargin: data['overall_profit_margin'] ?? '0.0',
      shops: shops,
    );
  }
}

class DailyShopData {
  final String shopId;
  final String shopName;
  final double dailyRevenue;
  final double dailyExpense;
  final double dailyProfit;
  final int dailyTransactions;
  final String profitMargin;

  DailyShopData({
    required this.shopId,
    required this.shopName,
    required this.dailyRevenue,
    required this.dailyExpense,
    required this.dailyProfit,
    required this.dailyTransactions,
    required this.profitMargin,
  });

  factory DailyShopData.fromJson(Map<String, dynamic> json) {
    return DailyShopData(
      shopId: json['shopid'] ?? '',
      shopName: json['shopname'] ?? '',
      dailyRevenue: (json['daily_revenue'] ?? 0).toDouble(),
      dailyExpense: (json['daily_expense'] ?? 0).toDouble(),
      dailyProfit: (json['daily_profit'] ?? 0).toDouble(),
      dailyTransactions: json['daily_transactions'] ?? 0,
      profitMargin: json['profit_margin'] ?? '0.0',
    );
  }
}

class Shop {
  final String shopId;
  final String shopName;
  final double annualDeposit;
  final double annualWithdraw;
  final Map<int, double>
      dailyDeposits; // เก็บข้อมูลรายวัน deposit_1 ถึง deposit_365
  final Map<int, double>
      dailyWithdraws; // เก็บข้อมูลรายวัน withdraw_1 ถึง withdraw_365

  // สถานะเอกสาร
  final String? documentPeriod; // 'daily' หรือ 'weekly'
  final bool? hasRevenueDoc;
  final bool? hasExpenseDoc;
  final bool? hasProfitDoc;
  final String? revenueFileName;
  final String? expenseFileName;
  final String? profitFileName;
  final DateTime? documentUploadDate;

  String status;

  Shop({
    required this.shopId,
    required this.shopName,
    required this.annualDeposit,
    required this.annualWithdraw,
    required this.dailyDeposits,
    required this.dailyWithdraws,
    this.documentPeriod,
    this.hasRevenueDoc,
    this.hasExpenseDoc,
    this.hasProfitDoc,
    this.revenueFileName,
    this.expenseFileName,
    this.profitFileName,
    this.documentUploadDate,
    this.status = '',
  });

  // Helper methods สำหรับสถานะเอกสาร
  bool get hasAnyDocument =>
      (hasRevenueDoc ?? false) ||
      (hasExpenseDoc ?? false) ||
      (hasProfitDoc ?? false);

  bool get hasAllDocuments =>
      (hasRevenueDoc ?? false) &&
      (hasExpenseDoc ?? false) &&
      (hasProfitDoc ?? false);

  int get documentCount {
    int count = 0;
    if (hasRevenueDoc ?? false) count++;
    if (hasExpenseDoc ?? false) count++;
    if (hasProfitDoc ?? false) count++;
    return count;
  }

  double get annualProfit {
    return annualDeposit - annualWithdraw;
  }

  // รายรับรายจ่ายรายวัน
  double getDailyDeposit(int day) {
    return dailyDeposits[day] ?? 0.0;
  }

  double getDailyWithdraw(int day) {
    return dailyWithdraws[day] ?? 0.0;
  }

  double getDailyProfit(int day) {
    return getDailyDeposit(day) - getDailyWithdraw(day);
  }

  // method ใหม่ที่รับ DateTime
  double getDailyDepositByDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return getDailyDeposit(dayOfYear);
  }

  double getDailyWithdrawByDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
    return getDailyWithdraw(dayOfYear);
  }

  double getDailyProfitByDate(DateTime date) {
    return getDailyDepositByDate(date) - getDailyWithdrawByDate(date);
  }

  // เก็บ method เดิมไว้เพื่อ backward compatibility (ใช้ข้อมูลรายวันแทน)
  double getMonthlyDeposit(int month) {
    return getDailyDeposit(latestDay);
  }

  double getMonthlyWithdraw(int month) {
    return getDailyWithdraw(latestDay);
  }

  double getMonthlyProfit(int month) {
    return getDailyProfit(latestDay);
  }

  // หาวันล่าสุดที่มีการทำรายการ
  int get latestDay {
    for (int day = 365; day >= 1; day--) {
      if (getDailyDeposit(day) > 0 || getDailyWithdraw(day) > 0) {
        return day;
      }
    }
    return 365; // default วันสุดท้ายของปี
  }

  // เก็บ method เดิมไว้เพื่อ backward compatibility
  int get latestMonth {
    return 12; // default เดือนธันวาคม
  }

  // ตั้งค่าวันที่เลือก (เก็บไว้เพื่อ compatibility)
  void setSelectedDay(int day) {
    // ไม่ต้องทำอะไร เพราะ Shop ใช้ข้อมูลรายวันจาก Maps แล้ว
  }

  // สำหรับ backward compatibility
  void setSelectedMonth(int month) {
    // ไม่ต้องทำอะไร
  }

  factory Shop.fromJson(Map<String, dynamic> json) {
    // สร้าง Maps สำหรับเก็บข้อมูลรายวัน
    Map<int, double> dailyDeposits = {};
    Map<int, double> dailyWithdraws = {};

    // วนลูปสร้างข้อมูลรายวัน 365 วัน
    for (int day = 1; day <= 365; day++) {
      dailyDeposits[day] = (json['deposit_$day'] ?? 0).toDouble();
      dailyWithdraws[day] = (json['withdraw_$day'] ?? 0).toDouble();
    }

    // Parse document status (ปลอดภัยแม้ Backend ยังไม่มีฟิลด์เหล่านี้)
    DateTime? uploadDate;
    if (json.containsKey('document_upload_date') &&
        json['document_upload_date'] != null) {
      try {
        uploadDate = DateTime.parse(json['document_upload_date']);
      } catch (e) {
        uploadDate = null;
      }
    }

    return Shop(
      shopId: json['shopid'] ?? '',
      shopName: json['shopname'] ?? '',
      annualDeposit: (json['annual_deposit'] ?? 0).toDouble(),
      annualWithdraw: (json['annual_withdraw'] ?? 0).toDouble(),
      dailyDeposits: dailyDeposits,
      dailyWithdraws: dailyWithdraws,
      // ฟิลด์เหล่านี้จะเป็น null ถ้า Backend ยังไม่มี
      documentPeriod:
          json.containsKey('document_period') ? json['document_period'] : null,
      hasRevenueDoc:
          json.containsKey('has_revenue_doc') ? json['has_revenue_doc'] : null,
      hasExpenseDoc:
          json.containsKey('has_expense_doc') ? json['has_expense_doc'] : null,
      hasProfitDoc:
          json.containsKey('has_profit_doc') ? json['has_profit_doc'] : null,
      revenueFileName: json.containsKey('revenue_file_name')
          ? json['revenue_file_name']
          : null,
      expenseFileName: json.containsKey('expense_file_name')
          ? json['expense_file_name']
          : null,
      profitFileName: json.containsKey('profit_file_name')
          ? json['profit_file_name']
          : null,
      documentUploadDate: uploadDate,
    );
  }

  factory Shop.fromNewApiJson(Map<String, dynamic> json) {
    Map<int, double> dailyDeposits = {};
    Map<int, double> dailyWithdraws = {};

    // Parse dailyDeposits และ dailyWithdraws จาก API (รูปแบบใหม่)
    if (json.containsKey('dailyDeposits') && json['dailyDeposits'] is Map) {
      final deposits = json['dailyDeposits'] as Map;
      deposits.forEach((key, value) {
        final dayOfYear = int.tryParse(key.toString());
        if (dayOfYear != null && dayOfYear >= 1 && dayOfYear <= 365) {
          dailyDeposits[dayOfYear] = (value ?? 0).toDouble();
        }
      });
    }

    if (json.containsKey('dailyWithdraws') && json['dailyWithdraws'] is Map) {
      final withdraws = json['dailyWithdraws'] as Map;
      withdraws.forEach((key, value) {
        final dayOfYear = int.tryParse(key.toString());
        if (dayOfYear != null && dayOfYear >= 1 && dayOfYear <= 365) {
          dailyWithdraws[dayOfYear] = (value ?? 0).toDouble();
        }
      });
    }

    // ถ้ายังไม่มีข้อมูล ลอง parse daily records ถ้ามี
    if (dailyDeposits.isEmpty && json.containsKey('daily_records') && json['daily_records'] is List) {
      final dailyRecords = json['daily_records'] as List;

      for (var record in dailyRecords) {
        final day = record['day'] as int? ?? 0;
        if (day >= 1 && day <= 365) {
          dailyDeposits[day] = (record['deposit'] ?? 0).toDouble();
          dailyWithdraws[day] = (record['withdraw'] ?? 0).toDouble();
        }
      }
    }
    
    // ถ้ายังไม่มีข้อมูล ลองหาข้อมูลรายวันในรูปแบบอื่น (deposit_1, deposit_2, ...)
    if (dailyDeposits.isEmpty) {
      for (int day = 1; day <= 365; day++) {
        final depositKey = 'deposit_$day';
        final withdrawKey = 'withdraw_$day';

        if (json.containsKey(depositKey)) {
          dailyDeposits[day] = (json[depositKey] ?? 0).toDouble();
        }
        if (json.containsKey(withdrawKey)) {
          dailyWithdraws[day] = (json[withdrawKey] ?? 0).toDouble();
        }
      }
    }

    // คำนวณ annual totals จากข้อมูลรายวัน หรือใช้ข้อมูลจาก API
    double annualDeposit =
        dailyDeposits.values.fold(0.0, (sum, value) => sum + value);
    double annualWithdraw =
        dailyWithdraws.values.fold(0.0, (sum, value) => sum + value);

    // ถ้าไม่มีข้อมูลรายวัน ให้ใช้ข้อมูลจาก API
    if (annualDeposit == 0 && annualWithdraw == 0) {
      // ใช้ annual_revenue เป็น deposit และ annual_expense เป็น withdraw
      annualDeposit = (json['annual_revenue'] ?? 0).toDouble();
      annualWithdraw = (json['annual_expense'] ?? 0).toDouble();

      // สร้างข้อมูลรายวันจาก daily_average ถ้ามี
      if (json.containsKey('daily_average_revenue') &&
          json.containsKey('daily_average_expense')) {
        final dailyRevenue = (json['daily_average_revenue'] ?? 0).toDouble();
        final dailyExpense = (json['daily_average_expense'] ?? 0).toDouble();

        // สร้างข้อมูลรายวันสำหรับ 365 วัน (ใช้ข้อมูลเฉลี่ยรายวัน)
        for (int day = 1; day <= 365; day++) {
          dailyDeposits[day] = dailyRevenue;
          dailyWithdraws[day] = dailyExpense;
        }
      }
    }

    // Parse document status จาก API
    DateTime? uploadDate;
    if (json.containsKey('document_upload_date') &&
        json['document_upload_date'] != null) {
      try {
        uploadDate = DateTime.parse(json['document_upload_date']);
      } catch (e) {
        uploadDate = null;
      }
    }

    // ตรวจสอบสถานะเอกสารจากชื่อไฟล์ที่มีใน API
    final revenueFileName = json['revenue_file_name'];
    final expenseFileName = json['expense_file_name'];
    final profitFileName = json['profit_file_name'];

    // ใช้ข้อมูลจาก Backend โดยตรง ไม่แก้ไข
    return Shop(
      shopId: json['shopid'] ?? json['shop_id'] ?? json['shopId'] ?? '',
      shopName: json['shopname'] ?? json['shop_name'] ?? json['shopName'] ?? '',
      annualDeposit: (json['annual_revenue'] ?? annualDeposit).toDouble(),
      annualWithdraw: (json['annual_expense'] ?? annualWithdraw).toDouble(),
      dailyDeposits: dailyDeposits,
      dailyWithdraws: dailyWithdraws,
      // ข้อมูลสถานะเอกสารจาก API จริง
      documentPeriod: json['document_period'] ?? json['submission_type'],
      hasRevenueDoc: json['has_revenue_doc'] ??
          (revenueFileName != null && revenueFileName.toString().isNotEmpty),
      hasExpenseDoc: json['has_expense_doc'] ??
          (expenseFileName != null && expenseFileName.toString().isNotEmpty),
      hasProfitDoc: json['has_profit_doc'] ??
          (profitFileName != null && profitFileName.toString().isNotEmpty),
      revenueFileName: revenueFileName?.toString(),
      expenseFileName: expenseFileName?.toString(),
      profitFileName: profitFileName?.toString(),
      documentUploadDate: uploadDate,
    );
  }

  factory Shop.fromNewApiWithDocuments(Map<String, dynamic> json) {
    Map<int, double> dailyDeposits = {};
    Map<int, double> dailyWithdraws = {};

    // Parse daily records ถ้ามี
    if (json.containsKey('daily_records') && json['daily_records'] is List) {
      final dailyRecords = json['daily_records'] as List;

      for (var record in dailyRecords) {
        final day = record['day'] as int? ?? 0;
        if (day >= 1 && day <= 365) {
          dailyDeposits[day] = (record['deposit'] ?? 0).toDouble();
          dailyWithdraws[day] = (record['withdraw'] ?? 0).toDouble();
        }
      }
    } else {
      // ลองหาข้อมูลรายวันในรูปแบบอื่น (deposit_1, deposit_2, ...)
      for (int day = 1; day <= 365; day++) {
        final depositKey = 'deposit_$day';
        final withdrawKey = 'withdraw_$day';

        if (json.containsKey(depositKey)) {
          dailyDeposits[day] = (json[depositKey] ?? 0).toDouble();
        }
        if (json.containsKey(withdrawKey)) {
          dailyWithdraws[day] = (json[withdrawKey] ?? 0).toDouble();
        }
      }
    }

    // คำนวณ annual totals จากข้อมูลรายวัน หรือใช้ข้อมูลจาก API
    double annualDeposit =
        dailyDeposits.values.fold(0.0, (sum, value) => sum + value);
    double annualWithdraw =
        dailyWithdraws.values.fold(0.0, (sum, value) => sum + value);

    // ถ้าไม่มีข้อมูลรายวัน ให้ใช้ข้อมูลจาก API ใหม่
    if (annualDeposit == 0 && annualWithdraw == 0) {
      // ใช้ annual_revenue และ annual_expense จาก API ใหม่
      annualDeposit = (json['annual_revenue'] ?? 0).toDouble();
      annualWithdraw = (json['annual_expense'] ?? 0).toDouble();

      // สร้างข้อมูลรายวันจากข้อมูลเฉลี่ยรายวันที่ API ให้มา
      if (json.containsKey('daily_average_revenue') &&
          json.containsKey('daily_average_expense')) {
        final dailyRevenue = (json['daily_average_revenue'] ?? 0).toDouble();
        final dailyExpense = (json['daily_average_expense'] ?? 0).toDouble();

        // สร้างข้อมูลรายวันสำหรับ 365 วัน (ใช้ข้อมูลเฉลี่ยรายวัน)
        for (int day = 1; day <= 365; day++) {
          dailyDeposits[day] = dailyRevenue;
          dailyWithdraws[day] = dailyExpense;
        }
      } else {
        // ใช้ข้อมูลรายปีแยกเฉลี่ยเป็นรายวัน
        final dailyRevenue = annualDeposit / 365;
        final dailyExpense = annualWithdraw / 365;

        for (int day = 1; day <= 365; day++) {
          dailyDeposits[day] = dailyRevenue;
          dailyWithdraws[day] = dailyExpense;
        }
      }
    }

    // Parse document status จาก API ใหม่
    DateTime? uploadDate;
    if (json.containsKey('document_upload_date') &&
        json['document_upload_date'] != null &&
        json['document_upload_date'] != '') {
      try {
        uploadDate = DateTime.parse(json['document_upload_date']);
      } catch (e) {
        uploadDate = null;
      }
    }

    // ตรวจสอบสถานะเอกสารจากชื่อไฟล์ที่มีใน API
    final revenueFileName = json['revenue_file_name'];
    final expenseFileName = json['expense_file_name'];
    final profitFileName = json['profit_file_name'];

    return Shop(
      shopId: json['shopid'] ?? json['shopId'] ?? json['shop_id'] ?? '',
      shopName: json['shopname'] ?? json['shopName'] ?? json['shop_name'] ?? '',
      annualDeposit: (json['annual_revenue'] ?? annualDeposit).toDouble(),
      annualWithdraw: (json['annual_expense'] ?? annualWithdraw).toDouble(),
      dailyDeposits: dailyDeposits,
      dailyWithdraws: dailyWithdraws,
      // ข้อมูลสถานะเอกสารจาก API จริง
      documentPeriod: json['document_period'] ??
          json['submission_type'] ??
          json['submissionType'],
      hasRevenueDoc: json['has_revenue_doc'] ??
          (revenueFileName != null && revenueFileName.toString().isNotEmpty),
      hasExpenseDoc: json['has_expense_doc'] ??
          (expenseFileName != null && expenseFileName.toString().isNotEmpty),
      hasProfitDoc: json['has_profit_doc'] ??
          (profitFileName != null && profitFileName.toString().isNotEmpty),
      revenueFileName: revenueFileName?.toString(),
      expenseFileName: expenseFileName?.toString(),
      profitFileName: profitFileName?.toString(),
      documentUploadDate: uploadDate,
    );
  }
}

class ShopsResponse {
  final Pagination pagination;
  final List<Shop> docDetails;

  ShopsResponse({
    required this.pagination,
    required this.docDetails,
  });

  factory ShopsResponse.fromJson(Map<String, dynamic> json) {
    // ตรวจสอบว่ามี wrapper "data" หรือไม่
    final data = json.containsKey('data') ? json['data'] : json;
    final shopsData = data['shops'] ?? data;

    return ShopsResponse(
      pagination: Pagination.fromJson(shopsData['pagination'] ?? {}),
      docDetails: (shopsData['docdetails'] as List<dynamic>?)
              ?.map((shop) => Shop.fromJson(shop))
              .toList() ??
          [],
    );
  }
}

class Pagination {
  final int currentPage;
  final int pageSize;
  final int totalPages;
  final int totalRecords;
  final bool hasNext;
  final bool hasPrevious;

  Pagination({
    required this.currentPage,
    required this.pageSize,
    required this.totalPages,
    required this.totalRecords,
    required this.hasNext,
    required this.hasPrevious,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['currentpage'] ?? 1,
      pageSize: json['pagesize'] ?? 50,
      totalPages: json['totalpages'] ?? 1,
      totalRecords: json['totalrecords'] ?? 0,
      hasNext: json['hasnext'] ?? false,
      hasPrevious: json['hasprevious'] ?? false,
    );
  }
}
