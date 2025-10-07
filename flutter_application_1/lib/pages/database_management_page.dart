import 'package:flutter/material.dart';
import 'tabs/purchase_tab.dart';
import 'tabs/sale_tab.dart';
import 'tabs/stock_tab.dart';
import 'tabs/payment_tab.dart';
import 'tabs/journal_tab.dart';

class DatabaseManagementPage extends StatefulWidget {
  const DatabaseManagementPage({super.key});

  @override
  State<DatabaseManagementPage> createState() => _DatabaseManagementPageState();
}

class _DatabaseManagementPageState extends State<DatabaseManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'จัดการข้อมูล',
          style: TextStyle(
            color: Color(0xFF1F2937),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: const Color(0xFF6B7280),
          indicatorColor: const Color(0xFF10B981),
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.shopping_cart), text: 'เอกสารซื้อ'),
            Tab(icon: Icon(Icons.receipt_long), text: 'เอกสารขาย'),
            Tab(icon: Icon(Icons.inventory), text: 'สต็อก'),
            Tab(icon: Icon(Icons.payment), text: 'การชำระเงิน'),
            Tab(icon: Icon(Icons.account_balance), text: 'บัญชี'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          PurchaseTransactionTab(),
          SaleInvoiceTab(),
          StockTransactionTab(),
          PaymentTransactionTab(),
          JournalTransactionTab(),
        ],
      ),
    );
  }
}
