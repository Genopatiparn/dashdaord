import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';
import '../services/api_service.dart';
import '../utils/tax_calculator.dart';

class TaxReportPage extends StatefulWidget {
  const TaxReportPage({super.key});

  @override
  State<TaxReportPage> createState() => _TaxReportPageState();
}

class _TaxReportPageState extends State<TaxReportPage> {
  List<Shop> shops = [];
  bool isLoading = true;
  String? error;
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final shopsData = await ApiService.getDashboardShops(
        selectedDate: selectedDate,
      );

      setState(() {
        shops = shopsData;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'รายงานภาษี',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Error: $error'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSummaryCard(),
                      const SizedBox(height: 20),
                      _buildShopsList(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildSummaryCard() {
    // คำนวณรวมทั้งหมด
    double totalAnnualProfit = 0;
    for (var shop in shops) {
      final profit = shop.annualDeposit - shop.annualWithdraw;
      totalAnnualProfit += profit;
    }

    final taxInfo = TaxCalculator.calculateTax(totalAnnualProfit);
    final riskLevel = TaxCalculator.getTaxRiskLevel(totalAnnualProfit);

    Color riskColor;
    IconData riskIcon;
    switch (riskLevel) {
      case 'low':
        riskColor = const Color(0xFF10B981);
        riskIcon = Icons.check_circle;
        break;
      case 'medium':
        riskColor = const Color(0xFFF59E0B);
        riskIcon = Icons.warning;
        break;
      case 'high':
        riskColor = const Color(0xFFEF4444);
        riskIcon = Icons.error;
        break;
      default:
        riskColor = const Color(0xFF6B7280);
        riskIcon = Icons.info;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.assessment,
                  color: Color(0xFF10B981),
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'สรุปภาษีรายปี',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      'ข้อมูลสะสมทั้งปี',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          _buildSummaryRow(
            'กำไรสุทธิรายปี',
            '฿${_formatCurrency(totalAnnualProfit)}',
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'ภาษีที่ต้องจ่าย',
            '฿${_formatCurrency(taxInfo['tax']!)}',
            const Color(0xFFEF4444),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'กำไรหลังหักภาษี',
            '฿${_formatCurrency(taxInfo['netProfitAfterTax']!)}',
            const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'อัตราภาษีเฉลี่ย',
            '${taxInfo['effectiveTaxRate']!.toStringAsFixed(2)}%',
            const Color(0xFF8B5CF6),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: riskColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: riskColor),
            ),
            child: Row(
              children: [
                Icon(riskIcon, color: riskColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ระดับความเสี่ยง',
                        style: TextStyle(
                          fontSize: 14,
                          color: riskColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        TaxCalculator.getTaxRiskDescription(riskLevel),
                        style: TextStyle(
                          fontSize: 13,
                          color: riskColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF6B7280),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildShopsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'รายละเอียดแต่ละร้าน',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 16),
        ...shops.map((shop) => _buildShopCard(shop)),
      ],
    );
  }

  Widget _buildShopCard(Shop shop) {
    final annualProfit = shop.annualDeposit - shop.annualWithdraw;
    final taxInfo = TaxCalculator.calculateTax(annualProfit);
    final riskLevel = TaxCalculator.getTaxRiskLevel(annualProfit);

    Color riskColor;
    switch (riskLevel) {
      case 'low':
        riskColor = const Color(0xFF10B981);
        break;
      case 'medium':
        riskColor = const Color(0xFFF59E0B);
        break;
      case 'high':
        riskColor = const Color(0xFFEF4444);
        break;
      default:
        riskColor = const Color(0xFF6B7280);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: riskColor.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: riskColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.shopName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      'รหัส: ${shop.shopId}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  riskLevel == 'low'
                      ? 'ปลอดภัย'
                      : riskLevel == 'medium'
                          ? 'เฝ้าระวัง'
                          : 'ติดตาม',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: riskColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _buildShopDetailRow('กำไรรายปี', annualProfit),
          const SizedBox(height: 8),
          _buildShopDetailRow('ภาษี', taxInfo['tax']!),
          const SizedBox(height: 8),
          _buildShopDetailRow('กำไรหลังภาษี', taxInfo['netProfitAfterTax']!),
        ],
      ),
    );
  }

  Widget _buildShopDetailRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
        Text(
          '฿${_formatCurrency(value)}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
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
