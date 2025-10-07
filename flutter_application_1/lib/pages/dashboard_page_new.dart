import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../widgets/shop_detail_dialog.dart';
import '../widgets/pagination_controls.dart';
import 'database_management_page.dart';
import 'tax_report_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardSummary? summary;
  List<Shop> shops = [];
  List<DailyShopData> dailyShopsData = [];
  bool isLoading = true;
  String? error;
  double totalProfit = 0;
  double totalDeposit = 0;
  double totalWithdraw = 0;
  String overallStatus = '';
  int selectedMonth = DateTime.now().month;
  int selectedDay = 365;
  DateTime selectedDate = DateTime.now();

  int onTargetCount = 0;
  int belowTargetCount = 0;
  int poorAbnormalCount = 0;

  int currentPage = 1;
  int itemsPerPage = 10;
  String? cardFilter;

  // เพิ่ม ScrollController สำหรับ horizontal scroll
  late ScrollController _horizontalScrollController;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
    // DashboardPage initialized
    loadData();
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    super.dispose();
  }

  List<Shop> removeDuplicateShops(List<Shop> shopsList) {
    final uniqueShops = <String, Shop>{};

    for (var shop in shopsList) {
      if (!uniqueShops.containsKey(shop.shopName)) {
        uniqueShops[shop.shopName] = shop;
      }
    }

    return uniqueShops.values.toList();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getDashboardSummary(selectedDate: selectedDate),
        ApiService.getDashboardShops(selectedDate: selectedDate),
      ]);

      final summaryData = results[0] as DashboardSummary;
      var shopsData = results[1] as List<Shop>;

      print('🔍 DEBUG: Raw shops data count: ${shopsData.length}');
      if (shopsData.isNotEmpty) {
        final firstShop = shopsData.first;
        print('🔍 DEBUG: First shop: ${firstShop.shopName}');
        print('🔍 DEBUG: Annual deposit: ${firstShop.annualDeposit}');
        print('🔍 DEBUG: Annual withdraw: ${firstShop.annualWithdraw}');
        print(
          '🔍 DEBUG: Daily deposits count: ${firstShop.dailyDeposits.length}',
        );
        print(
          '🔍 DEBUG: Daily withdraws count: ${firstShop.dailyWithdraws.length}',
        );
        print('🔍 DEBUG: Latest day: ${firstShop.latestDay}');

        // แสดง sample ข้อมูล dailyDeposits
        if (firstShop.dailyDeposits.isNotEmpty) {
          final sampleDays = firstShop.dailyDeposits.keys.take(5).toList();
          print('🔍 DEBUG: Sample daily deposits:');
          for (var day in sampleDays) {
            print('   Day $day: ${firstShop.dailyDeposits[day]}');
          }
        }
      }

      shopsData = removeDuplicateShops(shopsData);

      // ไม่ใช้ latestDay แล้ว ใช้วันที่เลือกโดยตรง
      // selectedDay จะถูกคำนวณจาก selectedDate

      dailyShopsData = summaryData.shops;

      // คำนวณจากข้อมูลร้านโดยตรง (เพราะ daily-summary API ไม่มีข้อมูล)
      int selectedDayOfYear =
          selectedDate.difference(DateTime(selectedDate.year, 1, 1)).inDays + 1;

      // ใช้วันที่เลือกโดยตรง ไม่ fallback ไปวันอื่น
      print('🔍 DEBUG: Selected day of year: $selectedDayOfYear');
      if (shopsData.isNotEmpty) {
        final depositOnSelectedDay = shopsData.first.getDailyDeposit(
          selectedDayOfYear,
        );
        print('🔍 DEBUG: Deposit on selected day: $depositOnSelectedDay');

        if (depositOnSelectedDay == 0) {
          print('⚠️ Day $selectedDayOfYear has no data, showing 0');
        }
      }

      print('📅 Using day of year: $selectedDayOfYear');
      print('🏪 Total shops: ${shopsData.length}');

      double dailyDeposit = 0;
      double dailyWithdraw = 0;

      for (var shop in shopsData) {
        final shopDeposit = shop.getDailyDeposit(selectedDayOfYear);
        final shopWithdraw = shop.getDailyWithdraw(selectedDayOfYear);

        print(
          '  ${shop.shopName}: Deposit=$shopDeposit, Withdraw=$shopWithdraw',
        );

        dailyDeposit += shopDeposit;
        dailyWithdraw += shopWithdraw;
      }

      double dailyProfit = dailyDeposit - dailyWithdraw;

      print('💰 Total Daily Deposit: $dailyDeposit');
      print('💸 Total Daily Withdraw: $dailyWithdraw');
      print('📊 Total Daily Profit: $dailyProfit');

      String status = '';
      final totalAmount = dailyDeposit + dailyWithdraw;
      if (totalAmount > 1800000) {
        status = 'ยอดเกิน 1.8M';
      } else if (totalAmount >= 1500000) {
        status = 'ยอด 1.5-1.8M';
      } else {
        status = 'ยอดต่ำกว่า 1.5M';
      }

      int onTarget = 0, belowTarget = 0, poorAbnormal = 0;

      // ใช้ข้อมูลจาก shop.getDailyDeposit/Withdraw เหมือนกับการคำนวณยอดรวม
      for (var shop in shopsData) {
        // ใช้ข้อมูลจาก dailyDeposits และ dailyWithdraws
        final shopDeposit = shop.getDailyDeposit(selectedDayOfYear);
        final shopWithdraw = shop.getDailyWithdraw(selectedDayOfYear);
        final dailyNet = shopDeposit - shopWithdraw;

        // ใช้เกณฑ์เดียวกับตาราง
        if (dailyNet > 1800000) {
          // เกิน 1.8M (>฿1,800,000/วัน)
          onTarget++;
        } else if (dailyNet >= 1500000) {
          // 1.5M-1.8M (฿1,500,000-฿1,800,000/วัน)
          belowTarget++;
        } else {
          // ต่ำกว่า 1.5M (<฿1,500,000/วัน)
          poorAbnormal++;
        }
      }

      setState(() {
        summary = summaryData;
        shops = shopsData;
        totalProfit = dailyProfit;
        totalDeposit = dailyDeposit;
        totalWithdraw = dailyWithdraw;
        overallStatus = status;
        onTargetCount = onTarget;
        belowTargetCount = belowTarget;
        poorAbnormalCount = poorAbnormal;
        isLoading = false;
      });

      // UI updated successfully with ${shops.length} unique shops
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      locale: const Locale('th', 'TH'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF10B981),
              onPrimary: Colors.white,
              onSurface: Color(0xFF1F2937),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        selectedDay = picked.difference(DateTime(picked.year, 1, 1)).inDays + 1;
      });
      await loadData();
    } else if (picked == null) {
      // กดยกเลิก - รีเซ็ตกลับไปวันที่ปัจจุบัน
      final today = DateTime.now();
      if (selectedDate.day != today.day ||
          selectedDate.month != today.month ||
          selectedDate.year != today.year) {
        setState(() {
          selectedDate = today;
          selectedDay = today.difference(DateTime(today.year, 1, 1)).inDays + 1;
        });
        await loadData();
      }
    }
  }

  List<Shop> getFilteredShops() {
    if (cardFilter == null) return shops;

    return shops.where((shop) {
      // ใช้ข้อมูลจาก shop.getDailyDeposit/Withdraw เหมือนกับตาราง
      final dailyDeposit = shop.getDailyDeposit(selectedDay);
      final dailyWithdraw = shop.getDailyWithdraw(selectedDay);
      final dailyNet = dailyDeposit - dailyWithdraw;

      switch (cardFilter) {
        case 'total':
          return true;
        case 'above_1_8m':
          return dailyNet > 1800000; // เกิน 1.8M (>฿1,800,000/วัน)
        case '1_5_to_1_8m':
          return dailyNet >= 1500000 &&
              dailyNet <= 1800000; // 1.5M-1.8M (฿1,500,000-฿1,800,000/วัน)
        case 'below_1_5m':
          return dailyNet < 1500000; // ต่ำกว่า 1.5M (<฿1,500,000/วัน)
        default:
          return true;
      }
    }).toList();
  }

  List<Shop> getPaginatedShops() {
    final filteredShops = getFilteredShops();
    final startIndex = (currentPage - 1) * itemsPerPage;
    final endIndex = (startIndex + itemsPerPage).clamp(0, filteredShops.length);

    if (startIndex >= filteredShops.length) {
      return [];
    }

    return filteredShops.sublist(startIndex, endIndex);
  }

  int getTotalPages() {
    final filteredShops = getFilteredShops();
    return (filteredShops.length / itemsPerPage).ceil();
  }

  void goToPage(int page) {
    final totalPages = getTotalPages();
    if (page >= 1 && page <= totalPages) {
      setState(() {
        currentPage = page;
      });
    }
  }

  void onCardTap(String filterType) {
    setState(() {
      cardFilter = cardFilter == filterType ? null : filterType;
      currentPage = 1;
    });
  }

  void showShopDetail(Shop shop) {
    // เปิด Dialog เดิม พร้อมเลือกดูวัน/เดือน/ปี
    ShopDetailDialog.show(context, shop, selectedDate, dailyShopsData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'แดชบอร์ดสำนักงานบัญชี',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Date picker button
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: OutlinedButton.icon(
              onPressed: () => _selectDate(context),
              icon: const Icon(Icons.calendar_today, size: 18),
              label: Text(
                '${selectedDate.day}/${selectedDate.month}/${selectedDate.year + 543}',
                style: const TextStyle(fontSize: 14),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF10B981),
                side: const BorderSide(color: Color(0xFF10B981)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          // Quick actions menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.menu, color: Color(0xFF374151)),
            offset: const Offset(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder: (BuildContext context) => [
              _buildPopupMenuItem(
                value: 'add_document',
                icon: Icons.assignment_add,
                title: 'เพิ่มเอกสารใหม่',
                subtitle: 'บันทึกเอกสารการทำงาน',
                color: const Color(0xFF6366F1),
              ),
              _buildPopupMenuItem(
                value: 'record_revenue',
                icon: Icons.payment,
                title: 'บันทึกรายรับ',
                subtitle: 'เพิ่มรายรับประจำเดือน',
                color: const Color(0xFF10B981),
              ),
              _buildPopupMenuItem(
                value: 'record_expense',
                icon: Icons.receipt_long,
                title: 'บันทึกรายจ่าย',
                subtitle: 'เพิ่มค่าใช้จ่ายประจำเดือน',
                color: const Color(0xFFF59E0B),
              ),
              _buildPopupMenuItem(
                value: 'tax_report',
                icon: Icons.account_balance_wallet,
                title: 'รายงานภาษี',
                subtitle: 'ดูภาษีและวางแผนภาษี',
                color: const Color(0xFFEF4444),
              ),
              _buildPopupMenuItem(
                value: 'analyze_data',
                icon: Icons.analytics,
                title: 'วิเคราะห์ข้อมูล',
                subtitle: 'ดูรายงานเชิงลึก',
                color: const Color(0xFF3B82F6),
              ),
              const PopupMenuDivider(),
              _buildPopupMenuItem(
                value: 'database_management',
                icon: Icons.storage,
                title: 'จัดการฐานข้อมูล',
                subtitle: 'ซื้อ/ขาย/สต็อก/บัญชี',
                color: const Color(0xFF8B5CF6),
              ),
            ],
            onSelected: (String value) {
              if (value == 'database_management') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DatabaseManagementPage(),
                  ),
                );
              } else if (value == 'tax_report') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TaxReportPage(),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('เลือก: $value'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              }
            },
          ),
        ],
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF10B981)),
                  SizedBox(height: 16),
                  Text(
                    'กำลังโหลดข้อมูล...',
                    style: TextStyle(color: Color(0xFF6B7280)),
                  ),
                ],
              ),
            )
          : error != null
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Color(0xFFDC2626),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'เกิดข้อผิดพลาดในการโหลดข้อมูล',
                      style: TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        error!,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: loadData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('ลองอีกครั้ง'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: loadData,
              color: const Color(0xFF10B981),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPerformanceCards(),
                    const SizedBox(height: 32),
                    _buildDataTable(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPerformanceCards() {
    return _buildResponsivePerformanceCards();
  }

  Widget _buildResponsivePerformanceCards() {
    final screenWidth = MediaQuery.of(context).size.width;

    // 📱 Responsive Breakpoints และการกำหนดค่า
    // ≥1400px: 4 คอลัมน์, spacing 16px, การ์ดขนาดปกติ
    // ≥1200px: 4 คอลัมน์, spacing 14px, การ์ดเตี้ยลงเล็กน้อย
    // ≥900px:  3 คอลัมน์, spacing 12px, การ์ดเตี้ยลงมากขึ้น
    // ≥600px:  2 คอลัมน์, spacing 10px, การ์ดเตี้ยมาก (ratio 2.2)
    // ≥480px:  2 คอลัมน์, spacing 8px, การ์ดเตี้ยมากที่สุด (ratio 2.5)
    // <480px:  1 คอลัมน์, spacing 8px, การ์ดแบบแถบ (ratio 4.0)

    int crossAxisCount;
    double spacing;
    double aspectRatio;

    if (screenWidth >= 1400) {
      // หน้าจอใหญ่มาก
      crossAxisCount = 4;
      spacing = 16;
      aspectRatio = 2.8; // การ์ดขนาดปกติ - เพิ่มความสูง
    } else if (screenWidth >= 1200) {
      // หน้าจอใหญ่
      crossAxisCount = 4;
      spacing = 14;
      aspectRatio = 2.9; // การ์ดเตี้ยลงเล็กน้อย - เพิ่มความสูง
    } else if (screenWidth >= 900) {
      // หน้าจอกลาง
      crossAxisCount = 3;
      spacing = 12;
      aspectRatio = 3.0; // การ์ดเตี้ยลงมากขึ้น - เพิ่มความสูง
    } else if (screenWidth >= 600) {
      // หน้าจอเล็ก
      crossAxisCount = 2;
      spacing = 10;
      aspectRatio = 2.0; // การ์ดเตี้ยมาก - เพิ่มความสูง
    } else if (screenWidth >= 480) {
      // หน้าจอเล็กมาก
      crossAxisCount = 2;
      spacing = 8;
      aspectRatio = 2.2; // การ์ดเตี้ยมากที่สุด - เพิ่มความสูง
    } else {
      // หน้าจอมือถือ
      crossAxisCount = 1;
      spacing = 8;
      aspectRatio = 4.0; // การ์ดแบบแถบ
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: EdgeInsets.all(spacing),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
        children: [
          _buildPerformanceCard(
            'ทั้งหมด',
            '${shops.length} ร้าน',
            '',
            const Color(0xFF3B82F6),
            Icons.business,
            'total',
            screenWidth,
            showFilterIndicator: screenWidth >= 600 && cardFilter != null,
          ),
          _buildPerformanceCard(
            'กำไรเกิน 1.8M',
            '$onTargetCount ร้าน',
            '',
            const Color(0xFFDC2626), // สีแดงสำหรับกำไรเกิน 1.8M
            Icons.trending_up,
            'above_1_8m',
            screenWidth,
          ),
          _buildPerformanceCard(
            'กำไร 1.5-1.8M',
            '$belowTargetCount ร้าน',
            '',
            const Color(0xFFF59E0B), // สีเหลืองคงเดิม
            Icons.remove,
            '1_5_to_1_8m',
            screenWidth,
          ),
          _buildPerformanceCard(
            'กำไรต่ำกว่า 1.5M',
            '$poorAbnormalCount ร้าน',
            '',
            const Color(0xFF10B981), // สีเขียวสำหรับกำไรต่ำกว่า 1.5M
            Icons.trending_down,
            'below_1_5m',
            screenWidth,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceCard(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
    String filterKey,
    double screenWidth, {
    bool showFilterIndicator = false,
  }) {
    final isActive = cardFilter == filterKey;

    // กำหนดขนาดและ style ตามขนาดหน้าจอ
    double cardWidth =
        screenWidth /
            (screenWidth >= 1400
                ? 4
                : screenWidth >= 900
                ? 3
                : 2) -
        32;

    // Dynamic sizing based on card width for better scalability
    double padding;
    double titleFontSize;
    double valueFontSize;
    double iconSize;
    bool showIcon;
    bool showSubtitle;
    int titleMaxLines;

    // Calculate font sizes based on card width for better scaling
    // Base sizes for a 200px wide card (optimal size)
    double baseTitleSize = 12.0;
    double baseValueSize = 24.0;
    double baseIconSize = 18.0;
    double basePadding = 16.0;

    // Calculate scale factor based on card width
    // Use logarithmic scaling for smoother transitions
    double scaleFactor = (cardWidth / 200.0).clamp(0.5, 1.6);

    // Apply different scaling rates for different elements
    titleFontSize = (baseTitleSize * scaleFactor).clamp(7.0, 16.0);
    valueFontSize = (baseValueSize * scaleFactor).clamp(12.0, 32.0);
    iconSize = (baseIconSize * scaleFactor).clamp(10.0, 24.0);
    padding = (basePadding * scaleFactor).clamp(6.0, 24.0);

    // Additional fine-tuning based on card width ranges
    if (cardWidth < 120) {
      // Very small cards - prioritize readability
      titleFontSize = titleFontSize * 0.9;
      valueFontSize = valueFontSize * 0.85;
      padding = padding * 0.8;
    } else if (cardWidth > 250) {
      // Large cards - can afford bigger text
      titleFontSize = titleFontSize * 1.1;
      valueFontSize = valueFontSize * 1.1;
    }

    // Responsive behavior based on screen width
    if (screenWidth >= 1400) {
      // หน้าจอใหญ่มาก - แสดงทุกอย่าง
      showIcon = true;
      showSubtitle = true;
      titleMaxLines = 2;
    } else if (screenWidth >= 1200) {
      // หน้าจอใหญ่ - แสดงทุกอย่าง
      showIcon = true;
      showSubtitle = true;
      titleMaxLines = 2;
    } else if (screenWidth >= 900) {
      // หน้าจอกลาง - แสดงทุกอย่าง
      showIcon = true;
      showSubtitle = true;
      titleMaxLines = 2;
    } else if (screenWidth >= 600) {
      // หน้าจอเล็ก - ซ่อน subtitle ในบางกรณี
      showIcon = true;
      showSubtitle = cardWidth >= 140; // แสดง subtitle เฉพาะเมื่อการ์ดกว้างพอ
      titleMaxLines = 2;
      // ลดขนาดฟอนต์เล็กน้อยสำหรับหน้าจอเล็ก
      titleFontSize = titleFontSize * 0.9;
      valueFontSize = valueFontSize * 0.9;
    } else if (screenWidth >= 480) {
      // หน้าจอเล็กมาก - ซ่อนไอคอนและ subtitle
      showIcon = cardWidth >= 120;
      showSubtitle = false;
      titleMaxLines = 1;
      // ลดขนาดฟอนต์มากขึ้น
      titleFontSize = titleFontSize * 0.8;
      valueFontSize = valueFontSize * 0.85;
    } else {
      // หน้าจอมือถือ - layout แนวนอน
      showIcon = true;
      showSubtitle = false;
      titleMaxLines = 1;
      // ลดขนาดฟอนต์สำหรับมือถือ
      titleFontSize = titleFontSize * 0.75;
      valueFontSize = valueFontSize * 0.8;
    }

    // Final clamp to ensure readable sizes with better ranges
    titleFontSize = titleFontSize.clamp(7.0, 18.0);
    valueFontSize = valueFontSize.clamp(12.0, 36.0);
    iconSize = iconSize.clamp(10.0, 28.0);

    // Debug info (can be removed in production)
    // print('Card width: $cardWidth, Scale: $scaleFactor, Title: $titleFontSize, Value: $valueFontSize');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isActive
              ? [color.withValues(alpha: 0.2), color.withValues(alpha: 0.12)]
              : [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? color : color.withValues(alpha: 0.4),
          width: isActive ? 2 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive
                ? color.withValues(alpha: 0.25)
                : color.withValues(alpha: 0.1),
            blurRadius: isActive ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onCardTap(filterKey),
          borderRadius: BorderRadius.circular(12),
          splashColor: color.withValues(alpha: 0.2),
          highlightColor: color.withValues(alpha: 0.1),
          hoverColor: color.withValues(alpha: 0.05),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(padding),
                child: screenWidth < 480
                    ? _buildHorizontalCardLayout(
                        title,
                        value,
                        subtitle,
                        color,
                        icon,
                        titleFontSize,
                        valueFontSize,
                        iconSize,
                        showIcon,
                        showSubtitle,
                        titleMaxLines,
                      )
                    : _buildVerticalCardLayout(
                        title,
                        value,
                        subtitle,
                        color,
                        icon,
                        titleFontSize,
                        valueFontSize,
                        iconSize,
                        showIcon,
                        showSubtitle,
                        titleMaxLines,
                      ),
              ),
              // Filter indicator
              if (showFilterIndicator && isActive)
                Positioned(
                  top: 4,
                  right: 4,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'กำลังกรอง',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth >= 900 ? 8 : 7,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalCardLayout(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
    double titleFontSize,
    double valueFontSize,
    double iconSize,
    bool showIcon,
    bool showSubtitle,
    int titleMaxLines,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF6B7280),
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: titleMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (showIcon) Icon(icon, color: color, size: iconSize),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: valueFontSize,
                fontWeight: FontWeight.bold,
                letterSpacing:
                    -0.5, // ลดระยะห่างระหว่างตัวอักษรเล็กน้อยเพื่อประหยัดพื้นที่
              ),
            ),
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                subtitle,
                style: TextStyle(
                  color: const Color(0xFF6B7280),
                  fontSize: (titleFontSize * 0.85).clamp(6.0, 14.0),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHorizontalCardLayout(
    String title,
    String value,
    String subtitle,
    Color color,
    IconData icon,
    double titleFontSize,
    double valueFontSize,
    double iconSize,
    bool showIcon,
    bool showSubtitle,
    int titleMaxLines,
  ) {
    return Row(
      children: [
        if (showIcon) ...[
          Icon(icon, color: color, size: iconSize),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: TextStyle(
                    color: const Color(0xFF6B7280),
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: titleMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: color,
                          fontSize: valueFontSize,
                          fontWeight: FontWeight.bold,
                          letterSpacing:
                              -0.5, // ลดระยะห่างระหว่างตัวอักษรเล็กน้อย
                        ),
                      ),
                    ),
                  ),
                  if (showSubtitle) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          subtitle,
                          style: TextStyle(
                            color: const Color(0xFF6B7280),
                            fontSize: (titleFontSize * 0.85).clamp(6.0, 14.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataTable() {
    final filteredShops = getFilteredShops();
    final paginatedShops = getPaginatedShops();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.people,
                        size: 20,
                        color: Color(0xFF374151),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'รายการลูกค้า ${cardFilter != null ? '(กรองแล้ว)' : ''} (${filteredShops.length} ร้าน)',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF374151),
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<String>(
                        onSelected: (String filterType) {
                          onCardTap(filterType);
                        },
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem<String>(
                            value: 'total',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.business,
                                  size: 16,
                                  color: Color(0xFF3B82F6),
                                ),
                                SizedBox(width: 8),
                                Text('แสดงทั้งหมด'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'above_1_8m',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.trending_up,
                                  size: 16,
                                  color: Color(0xFF10B981),
                                ),
                                SizedBox(width: 8),
                                Text('เกิน 1.8M'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: '1_5_to_1_8m',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.remove,
                                  size: 16,
                                  color: Color(0xFFF59E0B),
                                ),
                                SizedBox(width: 8),
                                Text('1.5-1.8M'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'below_1_5m',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.trending_down,
                                  size: 16,
                                  color: Color(0xFFDC2626),
                                ),
                                SizedBox(width: 8),
                                Text('ต่ำกว่า 1.5M'),
                              ],
                            ),
                          ),
                        ],
                        child: OutlinedButton.icon(
                          onPressed: null,
                          icon: const Icon(Icons.filter_list, size: 14),
                          label: Text(
                            cardFilter == null
                                ? 'กรอง'
                                : _getFilterDisplayName(cardFilter!),
                            style: const TextStyle(fontSize: 13),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: cardFilter != null
                                ? const Color(0xFF10B981)
                                : const Color(0xFF6B7280),
                            side: BorderSide(
                              color: cardFilter != null
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFD1D5DB),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.people, size: 14),
                          label: const Text(
                            'เพิ่มลูกค้าใหม่',
                            style: TextStyle(fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (filteredShops.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text(
                  'ไม่พบข้อมูลร้านค้า',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            Column(
              children: [
                // แสดงคำแนะนำการ scroll บนหน้าจอเล็ก
                if (MediaQuery.of(context).size.width < 600)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF3B82F6).withValues(alpha: 0.1),
                          const Color(0xFF1D4ED8).withValues(alpha: 0.1),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.drag_indicator,
                          size: 16,
                          color: const Color(0xFF3B82F6),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'เลื่อนซ้าย-ขวาเพื่อดูข้อมูลเพิ่มเติม • มี Scrollbar ด้านล่าง',
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF3B82F6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.more_horiz,
                          size: 16,
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ),
                // เพิ่ม Horizontal Scroll และปรับปรุงตาราง
                Scrollbar(
                  controller: _horizontalScrollController,
                  thumbVisibility: MediaQuery.of(context).size.width < 600,
                  trackVisibility: MediaQuery.of(context).size.width < 600,
                  thickness: MediaQuery.of(context).size.width < 600 ? 12 : 8,
                  radius: const Radius.circular(6),
                  scrollbarOrientation: ScrollbarOrientation.bottom,
                  child: SingleChildScrollView(
                    controller: _horizontalScrollController,
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width < 600
                          ? 950 // เพิ่มความกว้างเพื่อรองรับคอลัมน์ใหม่
                          : MediaQuery.of(context).size.width - 48,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFF9FAFB),
                        ),
                        dataRowMinHeight: 56,
                        dataRowMaxHeight: 56,
                        headingRowHeight: 56,
                        columnSpacing: MediaQuery.of(context).size.width < 600
                            ? 12
                            : 24, // ปรับ spacing ให้สม่ำเสมอ
                        horizontalMargin:
                            MediaQuery.of(context).size.width < 600
                            ? 12
                            : 20, // ปรับ margin ให้สม่ำเสมอ
                        showCheckboxColumn: false,
                        columns: [
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 140
                                  : 180, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'ชื่อร้านค้า',
                                  style: TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'รายรับรายวัน',
                                  style: TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            numeric: true,
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'รายจ่ายรายวัน',
                                  style: TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            numeric: true,
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'ยอดสุทธิรายวัน',
                                  style: TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            numeric: true,
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'กำไรรวมปี',
                                  style: TextStyle(
                                    color: Color(0xFF1F2937),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            numeric: true,
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'สถานะ',
                                  style: TextStyle(
                                    color: Color(0xFF374151),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: SizedBox(
                              width: MediaQuery.of(context).size.width < 600
                                  ? 110
                                  : 130, // ปรับความกว้างให้สม่ำเสมอ
                              child: const Center(
                                child: Text(
                                  'สถานะเอกสาร',
                                  style: TextStyle(
                                    color: Color(0xFF374151),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ],
                        rows: paginatedShops.asMap().entries.map((entry) {
                          final index = entry.key;
                          final shop = entry.value;

                          // ดึงข้อมูลรายวันจาก shop โดยตรง
                          final dailyDeposit = shop.getDailyDeposit(
                            selectedDay,
                          );
                          final dailyWithdraw = shop.getDailyWithdraw(
                            selectedDay,
                          );
                          final dailyNet = dailyDeposit - dailyWithdraw;
                          final annualProfit =
                              shop.annualDeposit - shop.annualWithdraw;

                          // ใช้กำไรสุทธิรายวันโดยตรงสำหรับการแสดงสถานะ
                          Color profitColorClass;
                          String status;
                          Color statusColor;
                          IconData statusIcon;

                          if (dailyNet > 1800000) {
                            // เกิน 1.8M บาท/วัน
                            profitColorClass = const Color(
                              0xFFDC2626,
                            ); // สีแดงสำหรับกำไรเกิน 1.8M
                            status = 'กำไรเกิน 1.8M';
                            statusColor = const Color(0xFFDC2626);
                            statusIcon = Icons.trending_up;
                          } else if (dailyNet >= 1500000) {
                            // 1.5M-1.8M บาท/วัน
                            profitColorClass = const Color(
                              0xFFF59E0B,
                            ); // สีเหลืองคงเดิม
                            status = 'กำไร 1.5-1.8M';
                            statusColor = const Color(0xFFF59E0B);
                            statusIcon = Icons.remove;
                          } else {
                            profitColorClass = const Color(
                              0xFF10B981,
                            ); // สีเขียวสำหรับกำไรต่ำกว่า 1.5M
                            status = 'กำไรต่ำกว่า 1.5M';
                            statusColor = const Color(0xFF10B981);
                            statusIcon = Icons.trending_down;
                          }
                          Color netColor = dailyNet >= 0
                              ? const Color(0xFF10B981)
                              : const Color(0xFFDC2626);

                          return DataRow(
                            onSelectChanged: (_) => showShopDetail(shop),
                            color: WidgetStateProperty.all(
                              index % 2 == 0
                                  ? Colors.white
                                  : const Color(0xFFFAFAFA),
                            ),
                            cells: [
                              DataCell(
                                Container(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 140
                                      : 180,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  alignment: Alignment.center,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        shop.shopName,
                                        style: TextStyle(
                                          fontSize:
                                              MediaQuery.of(
                                                    context,
                                                  ).size.width <
                                                  600
                                              ? 12
                                              : 14,
                                          color: const Color(0xFF1F2937),
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                        textAlign: TextAlign.center,
                                      ),
                                      Text(
                                        'รหัส: ${shop.shopId}',
                                        style: TextStyle(
                                          fontSize:
                                              MediaQuery.of(
                                                    context,
                                                  ).size.width <
                                                  600
                                              ? 10
                                              : 12,
                                          color: const Color(0xFF6B7280),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  alignment: Alignment.center,
                                  child: Text(
                                    '฿${_formatCompactCurrency(dailyDeposit)}',
                                    style: TextStyle(
                                      color: const Color(0xFF10B981),
                                      fontWeight: FontWeight.w600,
                                      fontSize:
                                          MediaQuery.of(context).size.width <
                                              600
                                          ? 12
                                          : 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  alignment: Alignment.center,
                                  child: Text(
                                    '฿${_formatCompactCurrency(dailyWithdraw)}',
                                    style: TextStyle(
                                      color: const Color(0xFFDC2626),
                                      fontWeight: FontWeight.w600,
                                      fontSize:
                                          MediaQuery.of(context).size.width <
                                              600
                                          ? 12
                                          : 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  alignment: Alignment.center,
                                  child: Text(
                                    '฿${_formatCompactCurrency(dailyNet)}',
                                    style: TextStyle(
                                      color: netColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize:
                                          MediaQuery.of(context).size.width <
                                              600
                                          ? 12
                                          : 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              DataCell(
                                Container(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  alignment: Alignment.center,
                                  child: Text(
                                    '฿${_formatCompactCurrency(annualProfit)}',
                                    style: TextStyle(
                                      color: profitColorClass,
                                      fontWeight: FontWeight.bold,
                                      fontSize:
                                          MediaQuery.of(context).size.width <
                                              600
                                          ? 12
                                          : 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  child: Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal:
                                            MediaQuery.of(context).size.width <
                                                600
                                            ? 8
                                            : 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            statusIcon,
                                            size: 16,
                                            color: statusColor,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              MediaQuery.of(
                                                        context,
                                                      ).size.width <
                                                      600
                                                  ? _getCompactStatus(status)
                                                  : status,
                                              style: TextStyle(
                                                color: statusColor,
                                                fontWeight: FontWeight.w500,
                                                fontSize:
                                                    MediaQuery.of(
                                                          context,
                                                        ).size.width <
                                                        600
                                                    ? 11
                                                    : 13,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              DataCell(
                                SizedBox(
                                  width: MediaQuery.of(context).size.width < 600
                                      ? 110
                                      : 130,
                                  child: Center(
                                    child: _buildDocumentStatus(shop),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
                // Filter indicator
                if (cardFilter != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.1),
                      border: Border(
                        top: BorderSide(
                          color: Colors.grey.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.filter_list,
                          size: 16,
                          color: const Color(0xFF10B981),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'กรองด้วย: ${_getFilterDisplayName(cardFilter!)}',
                          style: const TextStyle(
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => onCardTap(cardFilter!),
                          icon: const Icon(Icons.clear, size: 16),
                          label: const Text('ยกเลิกกรอง'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                // Pagination stats
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: Colors.grey.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'แสดง ${filteredShops.length} จาก ${shops.length} รายการ${cardFilter != null ? ' (กรองแล้ว)' : ''}',
                        style: const TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                PaginationControls(
                  currentPage: currentPage,
                  totalItems: filteredShops.length,
                  itemsPerPage: itemsPerPage,
                  onPageChanged: goToPage,
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ฟังก์ชันสำหรับแสดงตัวเลขแบบจำนวนเต็ม (ปรับปรุงให้แสดงผลถูกต้องตาม API)
  String _formatCompactCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }

  // เพิ่มฟังก์ชันสำหรับแสดงสถานะแบบย่อ
  String _getCompactStatus(String status) {
    switch (status) {
      case 'เกิน 1.8M':
        return '>1.8M';
      case '1.5-1.8M':
        return '1.5-1.8M';
      case 'ต่ำกว่า 1.5M':
        return '<1.5M';
      default:
        return status;
    }
  }

  String _getFilterDisplayName(String filterType) {
    switch (filterType) {
      case 'total':
        return 'ทั้งหมด';
      case 'above_1_8m':
        return 'กำไรเกิน 1.8M';
      case '1_5_to_1_8m':
        return 'กำไร 1.5-1.7M';
      case 'below_1_5m':
        return 'กำไรต่ำกว่า 1.5M';
      default:
        return 'กรอง';
    }
  }

  Widget _buildDocumentStatus(Shop shop) {
    // ใช้ข้อมูลจริงจาก Shop model แทนการสุ่ม
    final bool hasAnyDocument = shop.hasAnyDocument;
    final bool hasAllDocuments = shop.hasAllDocuments;
    final int documentCount = shop.documentCount;

    Color statusColor;
    IconData statusIcon;
    String statusText;
    String compactText;

    if (hasAllDocuments) {
      // อัพโหลดครบถ้วน (3/3)
      statusColor = const Color(0xFF10B981); // สีเขียว
      statusIcon = Icons.check_circle;
      statusText = 'อัพโหลดครบถ้วน';
      compactText = 'ครบ';
    } else if (hasAnyDocument) {
      // อัพโหลดไม่ครบ (1-2/3)
      statusColor = const Color(0xFFF59E0B); // สีเหลือง
      statusIcon = Icons.warning;
      statusText = 'อัพโหลดไม่ครบ ($documentCount/3)';
      compactText = '$documentCount/3';
    } else {
      // ยังไม่อัพโหลด (0/3)
      statusColor = const Color(0xFFDC2626); // สีแดง
      statusIcon = Icons.cancel;
      statusText = 'ยังไม่อัพโหลด';
      compactText = 'ยัง';
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width < 600 ? 6 : 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 14, color: statusColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              MediaQuery.of(context).size.width < 600
                  ? compactText
                  : statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w500,
                fontSize: MediaQuery.of(context).size.width < 600 ? 10 : 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return PopupMenuItem<String>(
      value: value,
      height: 72,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
