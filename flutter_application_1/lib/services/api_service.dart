import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dashboard_models.dart';

/// Service หลักสำหรับเรียก API ทั้งหมด
/// รวม Dashboard API และ Database API ไว้ที่เดียว
class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';

  // ==================== Dashboard APIs ====================

  /// ดึงข้อมูลร้านทั้งหมดพร้อมข้อมูลรายวัน
  /// ใช้สำหรับหน้า Dashboard
  static Future<List<Shop>> getDashboardShops({DateTime? selectedDate}) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final dateParam = selectedDate != null
          ? 'date=${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}&'
          : '';
      final url = '$baseUrl/dashboard/shops?${dateParam}t=$timestamp';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Connection timeout - Check if API server is running');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        print('🔍 API Response:');
        print('   success: ${data['success']}');
        
        if (!data.containsKey('success') || data['success'] != true) {
          throw Exception('API returned error response');
        }

        final shopsData = data['data']['shops'] as List;
        print('   shops count: ${shopsData.length}');
        
        if (shopsData.isNotEmpty) {
          final firstShop = shopsData[0];
          print('   First shop keys: ${firstShop.keys.join(", ")}');
          print('   shopId: ${firstShop['shopId']}');
          print('   shopName: ${firstShop['shopName']}');
          print('   annualDeposit: ${firstShop['annualDeposit']}');
          
          if (firstShop.containsKey('dailyDeposits')) {
            final dailyDeposits = firstShop['dailyDeposits'];
            print('   dailyDeposits type: ${dailyDeposits.runtimeType}');
            if (dailyDeposits is Map) {
              print('   dailyDeposits count: ${dailyDeposits.length}');
              final sampleKeys = dailyDeposits.keys.take(5).toList();
              print('   dailyDeposits sample keys: $sampleKeys');
              for (var key in sampleKeys) {
                print('      $key: ${dailyDeposits[key]}');
              }
            }
          }
        }
        
        // ใช้ fromNewApiJson เพราะ API ส่งมาเป็น camelCase
        return shopsData.map((shopJson) => Shop.fromNewApiJson(shopJson)).toList();
      } else {
        throw Exception('Failed to load shops: Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading shops: $e');
    }
  }

  /// ดึงข้อมูลสรุปรายวัน (ไม่ค่อยได้ใช้แล้ว)
  static Future<DashboardSummary> getDashboardSummary({DateTime? selectedDate}) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final dateParam = selectedDate != null
          ? 'date=${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}&'
          : '';
      final url = '$baseUrl/dashboard/daily-summary?${dateParam}t=$timestamp';

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Cache-Control': 'no-cache, no-store, must-revalidate',
        },
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return DashboardSummary.fromJson(data['data']);
      } else {
        throw Exception('Failed to load summary: Status ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error loading summary: $e');
    }
  }

  // ==================== Purchase APIs ====================

  /// ดึงรายการเอกสารซื้อ
  static Future<Map<String, dynamic>> getPurchases({
    String? branchSync = '000',
    String? statusCancel,
    String? docType,
    String? startDate,
    String? endDate,
    int limit = 100,
  }) async {
    final queryParams = <String, String>{
      if (branchSync != null) 'branch_sync': branchSync,
      if (statusCancel != null) 'status_cancel': statusCancel,
      if (docType != null) 'doc_type': docType,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/purchases').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load purchases');
    }
  }

  /// ดึงรายละเอียดเอกสารซื้อ
  static Future<Map<String, dynamic>> getPurchaseDetails(String branchSync, String docNo) async {
    final response = await http.get(Uri.parse('$baseUrl/purchases/$branchSync/$docNo/details'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load purchase details');
    }
  }

  /// ดึงสรุปเอกสารซื้อ
  static Future<Map<String, dynamic>> getPurchaseSummary({
    required String branchSync,
    required String startDate,
    required String endDate,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
    };

    final uri = Uri.parse('$baseUrl/purchases/summary').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load purchase summary');
    }
  }

  // ==================== Sale APIs ====================

  /// ดึงรายการเอกสารขาย
  static Future<Map<String, dynamic>> getSales({
    String? branchSync = '000',
    String? statusCancel,
    String? docType,
    String? startDate,
    String? endDate,
    int limit = 100,
  }) async {
    final queryParams = <String, String>{
      if (branchSync != null) 'branch_sync': branchSync,
      if (statusCancel != null) 'status_cancel': statusCancel,
      if (docType != null) 'doc_type': docType,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/sales').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load sales');
    }
  }

  /// ดึงรายละเอียดเอกสารขาย
  static Future<Map<String, dynamic>> getSaleDetails(String branchSync, String docNo) async {
    final response = await http.get(Uri.parse('$baseUrl/sales/$branchSync/$docNo/details'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load sale details');
    }
  }

  /// ดึงสรุปเอกสารขาย
  static Future<Map<String, dynamic>> getSaleSummary({
    required String branchSync,
    required String startDate,
    required String endDate,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
    };

    final uri = Uri.parse('$baseUrl/sales/summary').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load sale summary');
    }
  }

  /// ดึงสินค้าขายดี
  static Future<Map<String, dynamic>> getTopProducts({
    required String branchSync,
    required String startDate,
    required String endDate,
    int limit = 10,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/sales/top-products').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load top products');
    }
  }

  // ==================== Stock APIs ====================

  /// ดึงการเคลื่อนไหวสต็อก
  static Future<Map<String, dynamic>> getStockMovements({
    String? branchSync = '000',
    String? itemCode,
    String? docType,
    String? startDate,
    String? endDate,
    int limit = 100,
  }) async {
    final queryParams = <String, String>{
      if (branchSync != null) 'branch_sync': branchSync,
      if (itemCode != null) 'item_code': itemCode,
      if (docType != null) 'doc_type': docType,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/stock/movements').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load stock movements');
    }
  }

  /// ดึงยอดคงเหลือสต็อก
  static Future<Map<String, dynamic>> getStockBalance({
    required String branchSync,
    String? whCode,
  }) async {
    final queryParams = <String, String>{
      'branch_sync': branchSync,
      if (whCode != null) 'wh_code': whCode,
    };

    final uri = Uri.parse('$baseUrl/stock/balance').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load stock balance');
    }
  }

  // ==================== Payment APIs ====================

  /// ดึงรายการชำระเงิน
  static Future<Map<String, dynamic>> getPayments({
    String? branchSync = '000',
    String? statusCancel,
    String? startDate,
    String? endDate,
    int limit = 100,
  }) async {
    final queryParams = <String, String>{
      if (branchSync != null) 'branch_sync': branchSync,
      if (statusCancel != null) 'status_cancel': statusCancel,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/payments').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load payments');
    }
  }

  /// ดึงสรุปการชำระเงิน
  static Future<Map<String, dynamic>> getPaymentSummary({
    required String branchSync,
    required String startDate,
    required String endDate,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
    };

    final uri = Uri.parse('$baseUrl/payments/summary').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load payment summary');
    }
  }

  /// ดึงวิธีการชำระเงิน
  static Future<Map<String, dynamic>> getPaymentMethods({
    required String branchSync,
    required String startDate,
    required String endDate,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
    };

    final uri = Uri.parse('$baseUrl/payments/methods').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load payment methods');
    }
  }

  // ==================== Journal APIs ====================

  /// ดึงรายการบัญชี
  static Future<Map<String, dynamic>> getJournals({
    String? branchSync = '000',
    String? accountCode,
    String? startDate,
    String? endDate,
    int limit = 100,
  }) async {
    final queryParams = <String, String>{
      if (branchSync != null) 'branch_sync': branchSync,
      if (accountCode != null) 'account_code': accountCode,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      'limit': limit.toString(),
    };

    final uri = Uri.parse('$baseUrl/journals').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load journals');
    }
  }

  /// ดึงสรุปบัญชี
  static Future<Map<String, dynamic>> getAccountSummary({
    required String branchSync,
    required String startDate,
    required String endDate,
  }) async {
    final queryParams = {
      'branch_sync': branchSync,
      'start_date': startDate,
      'end_date': endDate,
    };

    final uri = Uri.parse('$baseUrl/journals/account-summary').replace(queryParameters: queryParams);
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load account summary');
    }
  }
}
