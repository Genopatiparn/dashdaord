import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/number_formatter.dart';

class StockTransactionTab extends StatefulWidget {
  const StockTransactionTab({super.key});

  @override
  State<StockTransactionTab> createState() => _StockTransactionTabState();
}

class _StockTransactionTabState extends State<StockTransactionTab> {
  bool isLoading = true;
  List<dynamic> stockBalance = [];
  List<dynamic> stockMovements = [];
  String? error;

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
        ApiService.getStockBalance(branchSync: '000'),
        ApiService.getStockMovements(branchSync: '000', limit: 50),
      ]);

      if (!mounted) return;

      setState(() {
        stockBalance = results[0]['data'];
        stockMovements = results[1]['data'];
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
            CircularProgressIndicator(color: Color(0xFF8B5CF6)),
            SizedBox(height: 16),
            Text('กำลังโหลดข้อมูลสต็อก...', style: TextStyle(color: Color(0xFF6B7280))),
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
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    final totalItems = stockBalance.length;
    final totalValue = stockBalance.fold<double>(0, (sum, item) => sum + toDouble(item['balance_amount']));
    final lowStock = stockBalance.where((item) => (item['balance_qty'] ?? 0) < 10).length;

    return RefreshIndicator(
      onRefresh: loadData,
      color: const Color(0xFF8B5CF6),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('สต็อก', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildStockCard('รายการสินค้า', '$totalItems', Icons.inventory_2, const Color(0xFF8B5CF6))),
                const SizedBox(width: 12),
                Expanded(child: _buildStockCard('มูลค่ารวม', '฿${formatNumber(totalValue)}', Icons.attach_money, const Color(0xFF10B981))),
                const SizedBox(width: 12),
                Expanded(child: _buildStockCard('สินค้าใกล้หมด', '$lowStock', Icons.warning, const Color(0xFFDC2626))),
              ],
            ),
            const SizedBox(height: 24),
            _buildStockBalanceTable(),
            const SizedBox(height: 24),
            _buildStockMovementsTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildStockCard(String title, String value, IconData icon, Color color) {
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

  Widget _buildStockBalanceTable() {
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
                const Text('สต็อกคงเหลือ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('แสดง ${stockBalance.length} รายการ', style: const TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columns: const [
                DataColumn(label: Text('รหัสสินค้า', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('ชื่อสินค้า', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('คลัง', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('คงเหลือ', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('มูลค่า', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: stockBalance.take(20).map((stock) {
                final qty = stock['balance_qty'] ?? 0;
                final isLowStock = qty < 10;

                return DataRow(cells: [
                  DataCell(Text(stock['item_code'] ?? '-')),
                  DataCell(SizedBox(width: 200, child: Text(stock['item_name'] ?? '-', overflow: TextOverflow.ellipsis))),
                  DataCell(Text(stock['wh_name'] ?? '-')),
                  DataCell(
                    Row(
                      children: [
                        Text('$qty', style: TextStyle(color: isLowStock ? const Color(0xFFDC2626) : null, fontWeight: isLowStock ? FontWeight.bold : null)),
                        if (isLowStock) const SizedBox(width: 4),
                        if (isLowStock) const Icon(Icons.warning, size: 16, color: Color(0xFFDC2626)),
                      ],
                    ),
                  ),
                  DataCell(Text('฿${formatNumber(stock['balance_amount'])}')),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockMovementsTable() {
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
                const Text('การเคลื่อนไหวสต็อก', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('แสดง ${stockMovements.length} รายการ', style: const TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
          const Divider(height: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF9FAFB)),
              columns: const [
                DataColumn(label: Text('วันที่', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('เอกสาร', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('สินค้า', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('จำนวน', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: stockMovements.take(20).map((movement) {
                final qty = movement['qty'] ?? 0;
                final isIn = qty > 0;

                return DataRow(cells: [
                  DataCell(Text(movement['doc_datetime'].toString().substring(0, 10))),
                  DataCell(Text(movement['doc_no'] ?? '-')),
                  DataCell(SizedBox(width: 150, child: Text(movement['item_name'] ?? '-', overflow: TextOverflow.ellipsis))),
                  DataCell(
                    Text(
                      '${qty > 0 ? '+' : ''}$qty',
                      style: TextStyle(color: isIn ? const Color(0xFF10B981) : const Color(0xFFDC2626), fontWeight: FontWeight.bold),
                    ),
                  ),
                ]);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
