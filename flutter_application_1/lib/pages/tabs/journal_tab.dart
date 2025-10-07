import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/number_formatter.dart';

class JournalTransactionTab extends StatefulWidget {
  const JournalTransactionTab({super.key});

  @override
  State<JournalTransactionTab> createState() => _JournalTransactionTabState();
}

class _JournalTransactionTabState extends State<JournalTransactionTab> {
  bool isLoading = true;
  List<dynamic> accountSummary = [];
  List<dynamic> journals = [];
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
        ApiService.getAccountSummary(
          branchSync: '000',
          startDate:
              '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}',
          endDate:
              '${endDate.year}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}',
        ),
        ApiService.getJournals(branchSync: '000', limit: 50),
      ]);

      if (!mounted) return;

      setState(() {
        accountSummary = results[0]['data'];
        journals = results[1]['data'];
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
            CircularProgressIndicator(color: Color(0xFFEC4899)),
            SizedBox(height: 16),
            Text(
              'กำลังโหลดข้อมูลบัญชี...',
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
                backgroundColor: const Color(0xFFEC4899),
              ),
              child: const Text('ลองอีกครั้ง'),
            ),
          ],
        ),
      );
    }

    final totalDebit = accountSummary.fold<double>(
      0,
      (sum, acc) => sum + toDouble(acc['total_debit']),
    );
    final totalCredit = accountSummary.fold<double>(
      0,
      (sum, acc) => sum + toDouble(acc['total_credit']),
    );

    return RefreshIndicator(
      onRefresh: loadData,
      color: const Color(0xFFEC4899),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'บัญชี',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'ระบบบัญชีและรายงานทางการเงิน',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildJournalCard(
                    'บัญชีทั้งหมด',
                    '${accountSummary.length}',
                    Icons.account_balance,
                    const Color(0xFFEC4899),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildJournalCard(
                    'เดบิตรวม',
                    '฿${formatNumber(totalDebit)}',
                    Icons.add_circle,
                    const Color(0xFF10B981),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildJournalCard(
                    'เครดิตรวม',
                    '฿${formatNumber(totalCredit)}',
                    Icons.remove_circle,
                    const Color(0xFFDC2626),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildAccountSummaryTable(),
            const SizedBox(height: 24),
            _buildJournalsTable(),
          ],
        ),
      ),
    );
  }

  Widget _buildJournalCard(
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

  Widget _buildAccountSummaryTable() {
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
                  'สรุปยอดบัญชี',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'แสดง ${accountSummary.length} บัญชี',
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
                    'รหัสบัญชี',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'ชื่อบัญชี',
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
                    'เดบิต',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'เครดิต',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'ยอดคงเหลือ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: accountSummary.take(20).map((account) {
                final debit = toDouble(account['total_debit']);
                final credit = toDouble(account['total_credit']);
                final balance = debit - credit;

                return DataRow(
                  cells: [
                    DataCell(Text(account['account_code'] ?? '-')),
                    DataCell(
                      SizedBox(
                        width: 200,
                        child: Text(
                          account['account_name'] ?? '-',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(Text(account['account_type'] ?? '-')),
                    DataCell(
                      Text(
                        '฿${formatNumber(debit)}',
                        style: const TextStyle(color: Color(0xFF10B981)),
                      ),
                    ),
                    DataCell(
                      Text(
                        '฿${formatNumber(credit)}',
                        style: const TextStyle(color: Color(0xFFDC2626)),
                      ),
                    ),
                    DataCell(
                      Text(
                        '฿${formatNumber(balance)}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: balance >= 0
                              ? const Color(0xFF10B981)
                              : const Color(0xFFDC2626),
                        ),
                      ),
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

  Widget _buildJournalsTable() {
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
                  'รายการบันทึกบัญชี',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'แสดง ${journals.length} รายการ',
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
                    'วันที่',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'เลขที่เอกสาร',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'บัญชี',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'เดบิต',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'เครดิต',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
              rows: journals.take(20).map((journal) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(journal['doc_datetime'].toString().substring(0, 10)),
                    ),
                    DataCell(Text(journal['doc_no'] ?? '-')),
                    DataCell(
                      SizedBox(
                        width: 150,
                        child: Text(
                          journal['account_name'] ?? '-',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        '฿${formatNumber(journal['debit'])}',
                        style: const TextStyle(color: Color(0xFF10B981)),
                      ),
                    ),
                    DataCell(
                      Text(
                        '฿${formatNumber(journal['credit'])}',
                        style: const TextStyle(color: Color(0xFFDC2626)),
                      ),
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
