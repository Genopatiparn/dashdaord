import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/number_formatter.dart';

class SaleInvoiceTab extends StatefulWidget {
  const SaleInvoiceTab({super.key});

  @override
  State<SaleInvoiceTab> createState() => _SaleInvoiceTabState();
}

class _SaleInvoiceTabState extends State<SaleInvoiceTab> {
  bool isLoading = true;
  Map<String, dynamic>? summary;
  List<dynamic> sales = [];
  List<dynamic> topProducts = [];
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
        ApiService.getSaleSummary(
          branchSync: '000',
          startDate: '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate: '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        ),
        ApiService.getSales(branchSync: '000', limit: 50),
        ApiService.getTopProducts(
          branchSync: '000',
          startDate: '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate: '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
          limit: 10,
        ),
      ]);

      if (!mounted) return;

      setState(() {
        summary = results[0]['data'];
        sales = results[1]['data'];
        topProducts = results[2]['data'];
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
            CircularProgressIndicator(color: Color(0xFF3B82F6)),
            SizedBox(height: 16),
            Text('กำลังโหลดข้อมูลเอกสารขาย...', style: TextStyle(color: Color(0xFF6B7280))),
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
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6)),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    final totalDocs = summary?['total_documents'] ?? 0;
    final totalAmount = toDouble(summary?['total_amount']);

    return RefreshIndicator(
      onRefresh: loadData,
      color: const Color(0xFF3B82F6),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('เอกสารขาย', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildCard('เอกสารทั้งหมด', '$totalDocs', Icons.description, const Color(0xFF3B82F6))),
                const SizedBox(width: 12),
                Expanded(child: _buildCard('ยอดขายรวม', '฿${formatNumber(totalAmount)}', Icons.attach_money, const Color(0xFF10B981))),
              ],
            ),
            const SizedBox(height: 24),
            _buildTopProducts(),
            const SizedBox(height: 24),
            _buildSalesTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14)),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildTopProducts() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF59E0B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.star, color: Color(0xFFF59E0B), size: 24),
              ),
              const SizedBox(width: 12),
              const Text('สินค้าขายดี Top 10', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 16),
          ...topProducts.take(10).map((product) {
            final itemName = product['item_name'] ?? '-';
            final totalQty = product['total_qty'] ?? 0;
            final totalAmount = toDouble(product['total_amount']);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: const Color(0xFFF59E0B).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text('${topProducts.indexOf(product) + 1}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFF59E0B)))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('$totalQty ชิ้น', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                  Text('฿${formatNumber(totalAmount)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSalesTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('รายการเอกสารขาย', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('แสดง ${sales.length} รายการ', style: const TextStyle(color: Color(0xFF6B7280))),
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
                DataColumn(label: Text('ลูกค้า', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('ยอดรวม', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: sales.take(20).map((sale) {
                return DataRow(cells: [
                  DataCell(Text(sale['doc_no'] ?? '-')),
                  DataCell(Text(sale['doc_datetime'].toString().substring(0, 10))),
                  DataCell(Text(sale['customer_name'] ?? 'ลูกค้าทั่วไป')),
                  DataCell(Text('฿${formatNumber(sale['total_amount'])}')),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
