import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import 'document_status_widget.dart';

class ShopDetailDialog extends StatefulWidget {
  final Shop shop;
  final DateTime selectedDate;
  final List<DailyShopData> dailyShopsData;
  final Function(DateTime)? onDateChanged;

  const ShopDetailDialog({
    super.key,
    required this.shop,
    required this.selectedDate,
    required this.dailyShopsData,
    this.onDateChanged,
  });

  static void show(
    BuildContext context,
    Shop shop,
    DateTime selectedDate,
    List<DailyShopData> dailyShopsData, {
    Function(DateTime)? onDateChanged,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => ShopDetailDialog(
        shop: shop,
        selectedDate: selectedDate,
        dailyShopsData: dailyShopsData,
        onDateChanged: onDateChanged,
      ),
    );
  }

  @override
  State<ShopDetailDialog> createState() => _ShopDetailDialogState();
}

class _ShopDetailDialogState extends State<ShopDetailDialog> {
  late DateTime currentDate;
  String viewMode = 'day'; // 'day', 'month', 'year'

  @override
  void initState() {
    super.initState();
    currentDate = widget.selectedDate;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate,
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
            // เพิ่มการกำหนด textTheme เพื่อให้ตัวเลขวันที่แสดงอย่างชัดเจน
            textTheme: Theme.of(context).textTheme.copyWith(
              bodyLarge: const TextStyle(
                fontSize: 14,
                color: Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
              ),
              bodyMedium: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
            // กำหนดสำหรับ DatePicker โดยเฉพาะ
            datePickerTheme: DatePickerThemeData(
              backgroundColor: Colors.white,
              headerBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
              headerForegroundColor: const Color.fromARGB(255, 0, 0, 0),
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                } else if (states.contains(WidgetState.disabled)) {
                  return Colors.grey.shade400;
                } else {
                  return const Color(0xFF1F2937);
                }
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color(0xFF10B981);
                }
                return Colors.transparent;
              }),
              dayOverlayColor: WidgetStateProperty.all(
                const Color(0xFF10B981).withValues(alpha: 0.1),
              ),
              todayForegroundColor: WidgetStateProperty.all(
                const Color(0xFF10B981),
              ),
              todayBackgroundColor: WidgetStateProperty.all(Colors.transparent),
              yearForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                } else {
                  return const Color(0xFF1F2937);
                }
              }),
              yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const Color(0xFF10B981);
                }
                return Colors.transparent;
              }),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != currentDate) {
      setState(() {
        currentDate = picked;
      });
      if (widget.onDateChanged != null) {
        widget.onDateChanged!(picked);
      }
    }
  }

  // คำนวณข้อมูลตามช่วงเวลา
  Map<String, double> _calculateData() {
    if (viewMode == 'day') {
      int dayOfYear =
          currentDate.difference(DateTime(currentDate.year, 1, 1)).inDays + 1;
      double deposit = widget.shop.getDailyDeposit(dayOfYear);
      double withdraw = widget.shop.getDailyWithdraw(dayOfYear);
      return {
        'deposit': deposit,
        'withdraw': withdraw,
        'net': deposit - withdraw,
      };
    } else if (viewMode == 'month') {
      // คำนวณรวมทั้งเดือน
      double totalDeposit = 0;
      double totalWithdraw = 0;
      int daysInMonth =
          DateTime(currentDate.year, currentDate.month + 1, 0).day;

      for (int day = 1; day <= daysInMonth; day++) {
        DateTime date = DateTime(currentDate.year, currentDate.month, day);
        int dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays + 1;
        totalDeposit += widget.shop.getDailyDeposit(dayOfYear);
        totalWithdraw += widget.shop.getDailyWithdraw(dayOfYear);
      }

      return {
        'deposit': totalDeposit,
        'withdraw': totalWithdraw,
        'net': totalDeposit - totalWithdraw,
      };
    } else {
      // year
      return {
        'deposit': widget.shop.annualDeposit,
        'withdraw': widget.shop.annualWithdraw,
        'net': widget.shop.annualDeposit - widget.shop.annualWithdraw,
      };
    }
  }

  String _getDateLabel() {
    if (viewMode == 'day') {
      int dayOfYear =
          currentDate.difference(DateTime(currentDate.year, 1, 1)).inDays + 1;
      return 'วันที่ ${currentDate.day}/${currentDate.month}/${currentDate.year + 543} (Day $dayOfYear)';
    } else if (viewMode == 'month') {
      const monthNames = [
        'มกราคม',
        'กุมภาพันธ์',
        'มีนาคม',
        'เมษายน',
        'พฤษภาคม',
        'มิถุนายน',
        'กรกฎาคม',
        'สิงหาคม',
        'กันยายน',
        'ตุลาคม',
        'พฤศจิกายน',
        'ธันวาคม'
      ];
      return 'เดือน${monthNames[currentDate.month - 1]} ${currentDate.year + 543}';
    } else {
      return 'ปี ${currentDate.year + 543}';
    }
  }

  String _getSectionTitle() {
    if (viewMode == 'day') {
      return 'ข้อมูลรายวัน (${currentDate.day}/${currentDate.month}/${currentDate.year + 543})';
    } else if (viewMode == 'month') {
      const monthNames = [
        'มกราคม',
        'กุมภาพันธ์',
        'มีนาคม',
        'เมษายน',
        'พฤษภาคม',
        'มิถุนายน',
        'กรกฎาคม',
        'สิงหาคม',
        'กันยายน',
        'ตุลาคม',
        'พฤศจิกายน',
        'ธันวาคม'
      ];
      return 'ข้อมูลรายเดือน (${monthNames[currentDate.month - 1]} ${currentDate.year + 543})';
    } else {
      return 'ข้อมูลรายปี (${currentDate.year + 543})';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _calculateData();
    final deposit = data['deposit']!;
    final withdraw = data['withdraw']!;
    final net = data['net']!;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.9,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Color(0xFF10B981),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.shop.shopName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'รหัสร้าน: ${widget.shop.shopId}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // View Mode Selector (วัน/เดือน/ปี)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildViewModeButton('วัน', 'day'),
                          ),
                          Expanded(
                            child: _buildViewModeButton('เดือน', 'month'),
                          ),
                          Expanded(
                            child: _buildViewModeButton('ปี', 'year'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Date Selector
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Color(0xFF10B981),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _getDateLabel(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF10B981),
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _selectDate(context),
                            child: const Text(
                              'เปลี่ยน',
                              style: TextStyle(
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Summary Section
                    _buildSectionCard(
                      title: _getSectionTitle(),
                      color: const Color(0xFF10B981),
                      children: [
                        _buildDetailRow(
                          viewMode == 'day'
                              ? 'เงินเข้ารายวัน'
                              : viewMode == 'month'
                                  ? 'เงินเข้ารายเดือน'
                                  : 'เงินเข้ารายปี',
                          '฿${_formatCurrency(deposit)}',
                          const Color(0xFF10B981),
                        ),
                        _buildDetailRow(
                          viewMode == 'day'
                              ? 'เงินออกรายวัน'
                              : viewMode == 'month'
                                  ? 'เงินออกรายเดือน'
                                  : 'เงินออกรายปี',
                          '฿${_formatCurrency(withdraw)}',
                          const Color(0xFF10B981),
                        ),
                        _buildDetailRow(
                          viewMode == 'day'
                              ? 'กำไรสุทธิรายวัน'
                              : viewMode == 'month'
                                  ? 'กำไรสุทธิรายเดือน'
                                  : 'กำไรสุทธิรายปี',
                          '฿${_formatCurrency(net)}',
                          const Color(0xFF10B981),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Document Status Section (แสดงเฉพาะโหมดวัน)
                    if (viewMode == 'day')
                      DocumentStatusWidget(
                        shop: widget.shop,
                        selectedDate: currentDate,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewModeButton(String label, String mode) {
    final isSelected = viewMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          viewMode = mode;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF10B981) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : const Color(0xFF6B7280),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return amount
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
  }
}
