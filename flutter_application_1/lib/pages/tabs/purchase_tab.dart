import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/number_formatter.dart';

class PurchaseTransactionTab extends StatefulWidget {
  const PurchaseTransactionTab({super.key});

  @override
  State<PurchaseTransactionTab> createState() =>
      _PurchaseTransactionTabState();
}

class _PurchaseTransactionTabState extends State<PurchaseTransactionTab> {
  bool isLoading = true;
  Map<String, dynamic>? summary;
  List<dynamic> purchases = [];
  String? error;

  // ใช้วันที่ปัจจุบัน (เหมือนหน้า Dashboard)
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getPurchaseSummary(
          branchSync: '000',
          startDate:
              '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate:
              '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        ),
        ApiService.getPurchases(branchSync: '000', limit: 50),
      ]);

      if (!mounted) return;

      setState(() {
        summary = results[0]['data'];
        purchases = results[1]['data'];
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Color(0xFF10B981)),
            SizedBox(height: 16),
            Text('กำลังโหลดข้อมูล...', style: TextStyle(color: Color(0xFF6B7280))),
          ],
        ),
      );
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Color(0xFFDC2626)),
            const SizedBox(height: 16),
            Text('เกิดข้อผิดพลาด: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: loadData,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadData,
      color: const Color(0xFF10B981),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 24),
            _buildSummaryCards(),
            const SizedBox(height: 32),
            _buildDataTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('เอกสารซื้อ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
            SizedBox(height: 4),
            Text('จัดการและติดตามเอกสารซื้อทั้งหมด', style: TextStyle(fontSize: 14, color: Color(0xFF6B7280))),
          ],
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              initialDateRange: DateTimeRange(start: startDate, end: endDate),
            );
            if (picked != null) {
              setState(() {
                startDate = picked.start;
                endDate = picked.end;
              });
              loadData();
            }
          },
          icon: const Icon(Icons.date_range, size: 18),
          label: Text('${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF10B981),
            side: const BorderSide(color: Color(0xFF10B981)),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final totalDocs = summary?['total_documents'] ?? 0;
    final totalAmount = toDouble(summary?['total_amount']);
    final totalVat = toDouble(summary?['total_vat_value']);

    return Row(
      children: [
        Expanded(child: _buildSummaryCard('เอกสารทั้งหมด', '$totalDocs', Icons.description, const Color(0xFF3B82F6))),
        const SizedBox(width: 12),
        Expanded(child: _buildSummaryCard('ยอดรวมสุทธิ', '฿${formatNumber(totalAmount)}', Icons.attach_money, const Color(0xFF10B981))),
        const SizedBox(width: 12),
        Expanded(child: _buildSummaryCard('ภาษีมูลค่าเพิ่ม', '฿${formatNumber(totalVat)}', Icons.receipt, const Color(0xFFF59E0B))),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          splashColor: color.withValues(alpha: 0.1),
          highlightColor: color.withValues(alpha: 0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text(title, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14, fontWeight: FontWeight.w500))),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Icon(icon, color: color, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: const Color(0xFF10B981).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.list_alt, color: Color(0xFF10B981), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('รายการเอกสารซื้อ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                        Text('แสดง ${purchases.length} รายการ', style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('ฟีเจอร์เพิ่มเอกสารกำลังพัฒนา'), backgroundColor: Color(0xFF10B981)),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('เพิ่มเอกสาร'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columns: const [
                DataColumn(label: Text('เลขที่เอกสาร', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('วันที่', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('เจ้าหนี้', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('ยอดรวม', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('สถานะ', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: purchases.take(20).map((purchase) {
                return DataRow(cells: [
                  DataCell(Text(purchase['doc_no'] ?? '-')),
                  DataCell(Text(purchase['doc_datetime'].toString().substring(0, 10))),
                  DataCell(Text(purchase['supplier_name'] ?? 'ไม่ระบุ')),
                  DataCell(Text('฿${formatNumber(purchase['total_amount'])}')),
                  DataCell(_buildStatusBadge(purchase['status_payment'] ?? 'Outstanding')),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String displayText;

    switch (status) {
      case 'Fully Paid':
        bgColor = const Color(0xFFD1FAE5);
        textColor = const Color(0xFF065F46);
        displayText = 'ชำระครบ';
        break;
      case 'Partially Paid':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFF92400E);
        displayText = 'ชำระบางส่วน';
        break;
      default:
        bgColor = const Color(0xFFFEE2E2);
        textColor = const Color(0xFF991B1B);
        displayText = 'ค้างชำระ';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(10)),
      child: Text(displayText, style: TextStyle(color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
