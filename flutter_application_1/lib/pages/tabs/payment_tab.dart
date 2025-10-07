import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/number_formatter.dart';

// ==================== Payment Tab ====================
class PaymentTransactionTab extends StatefulWidget {
  const PaymentTransactionTab({super.key});

  @override
  State<PaymentTransactionTab> createState() => _PaymentTransactionTabState();
}

class _PaymentTransactionTabState extends State<PaymentTransactionTab> {
  bool isLoading = true;
  List<dynamic> paymentSummary = [];
  Map<String, dynamic>? paymentMethods;
  List<dynamic> payments = [];
  String? error;

  DateTime startDate = DateTime(2025, 3, 1);
  DateTime endDate = DateTime(2025, 9, 30);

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
        ApiService.getPaymentSummary(
          branchSync: '000',
          startDate:
              '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate:
              '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        ),
        ApiService.getPaymentMethods(
          branchSync: '000',
          startDate:
              '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate:
              '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        ),
        ApiService.getPayments(branchSync: '000', limit: 50),
      ]);

      if (!mounted) return;

      setState(() {
        paymentSummary = results[0]['data'];
        paymentMethods = results[1]['data'];
        payments = results[2]['data'];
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
            CircularProgressIndicator(color: Color(0xFFF59E0B)),
            SizedBox(height: 16),
            Text(
              'กำลังโหลดข้อมูลการชำระเงิน...',
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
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
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
              ),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    final totalIn = toDouble(
      paymentSummary.firstWhere(
        (p) => p['pay_type'] == 'in',
        orElse: () => {},
      )['total_amount'],
    );
    final totalOut = toDouble(
      paymentSummary.firstWhere(
        (p) => p['pay_type'] == 'out',
        orElse: () => {},
      )['total_amount'],
    );
    final netCashFlow = totalIn - totalOut;

    return RefreshIndicator(
      onRefresh: loadData,
      color: const Color(0xFFF59E0B),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'การชำระเงิน',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'จัดการรายรับ-รายจ่ายและกระแสเงินสด',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildPaymentCard(
                    'รายรับ',
                    '฿${formatNumber(totalIn)}',
                    Icons.arrow_downward,
                    const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPaymentCard(
                    'รายจ่าย',
                    '฿${formatNumber(totalOut)}',
                    Icons.arrow_upward,
                    const Color(0xFFDC2626),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPaymentCard(
                    'กระแสเงินสด',
                    '฿${formatNumber(netCashFlow)}',
                    Icons.account_balance_wallet,
                    netCashFlow >= 0
                        ? const Color(0xFF10B981)
                        : const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildPaymentMethodsCard(),
            const SizedBox(height: 24),
            _buildPaymentsTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodsCard() {
    final cash = toDouble(paymentMethods?['cash_total']);
    final transfer = toDouble(paymentMethods?['transfer_total']);
    final card = toDouble(paymentMethods?['card_total']);
    final total = cash + transfer + card;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          const Text(
            'วิธีการชำระเงิน',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildMethodRow('เงินสด', cash, total, const Color(0xFF10B981)),
          _buildMethodRow('โอนเงิน', transfer, total, const Color(0xFF3B82F6)),
          _buildMethodRow('บัตรเครดิต', card, total, const Color(0xFFF59E0B)),
        ],
      ),
    );
  }

  Widget _buildMethodRow(
    String method,
    double amount,
    double total,
    Color color,
  ) {
    final percentage = total > 0 ? (amount / total * 100) : 0.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(method, style: const TextStyle(fontWeight: FontWeight.w500)),
              Text(
                '฿${formatNumber(amount)} (${percentage.toStringAsFixed(1)}%)',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'รายการชำระเงิน',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'แสดง ${payments.length} รายการ',
                  style: const TextStyle(color: Color(0xFF6B7280)),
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
                DataColumn(
                  label: Text(
                    'เลขที่เอกสาร',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'วันที่',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'ประเภท',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'ยอดเงิน',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'เงินสด',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'โอน',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: payments.take(20).map((payment) {
                final payType = payment['pay_type'] ?? '';
                final isIn = payType == 'in';

                return DataRow(
                  cells: [
                    DataCell(Text(payment['doc_no'] ?? '-')),
                    DataCell(
                      Text(payment['doc_datetime'].toString().substring(0, 10)),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isIn
                              ? const Color(0xFFD1FAE5)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isIn ? 'รับเงิน' : 'จ่ายเงิน',
                          style: TextStyle(
                            color: isIn
                                ? const Color(0xFF065F46)
                                : const Color(0xFF991B1B),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    DataCell(
                      Text('฿${formatNumber(payment['total_net_amount'])}'),
                    ),
                    DataCell(Text('฿${formatNumber(payment['cash_amount'])}')),
                    DataCell(
                      Text('฿${formatNumber(payment['transfer_amount'])}'),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

