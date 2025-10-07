# 🎭 วิธีใช้ข้อมูลทดสอบชั่วคราว

## ปัญหา
Backend ส่งข้อมูลเป็น 0 ทั้งหมด เพราะ:
- Database ไม่มีข้อมูล
- Backend query ผิด
- Date/Year ไม่ตรงกัน

## วิธีแก้ชั่วคราว
ใช้ข้อมูลทดสอบใน Frontend ก่อน จนกว่า Backend จะแก้ไขเสร็จ

## ขั้นตอน

### 1. แก้ไข ApiService ให้ใช้ข้อมูลทดสอบ

เปิดไฟล์: `lib/services/api_service.dart`

แก้ไข method `getDashboardShops`:

```dart
static Future<List<Shop>> getDashboardShops({DateTime? selectedDate}) async {
  // ⚠️ ใช้ข้อมูลทดสอบชั่วคราว
  // TODO: ลบออกเมื่อ Backend แก้ไขเสร็จ
  return _getMockShops();
}

// เพิ่ม method นี้
static List<Shop> _getMockShops() {
  // สร้างข้อมูล dailyDeposits (365 วัน)
  final dailyDeposits = <int, double>{};
  final dailyWithdraws = <int, double>{};
  
  for (int day = 1; day <= 365; day++) {
    // สุ่มข้อมูลรายรับ 100,000 - 500,000
    dailyDeposits[day] = 100000 + (day * 1000).toDouble();
    // สุ่มข้อมูลรายจ่าย 50,000 - 250,000
    dailyWithdraws[day] = 50000 + (day * 500).toDouble();
  }
  
  return [
    Shop(
      shopId: 'SHOP000001',
      shopName: 'ร้านทดสอบ 1',
      annualDeposit: 50000000,
      annualWithdraw: 30000000,
      dailyDeposits: dailyDeposits,
      dailyWithdraws: dailyWithdraws,
      latestDay: 279,
    ),
    Shop(
      shopId: 'SHOP000002',
      shopName: 'ร้านทดสอบ 2',
      annualDeposit: 80000000,
      annualWithdraw: 45000000,
      dailyDeposits: dailyDeposits,
      dailyWithdraws: dailyWithdraws,
      latestDay: 279,
    ),
  ];
}
```

### 2. Restart Flutter App

```bash
# กด Ctrl+C เพื่อหยุด
# แล้วรันใหม่
flutter run
```

## ผลลัพธ์
- ✅ จะเห็นข้อมูลในตาราง
- ✅ จะเห็นยอดรวม
- ✅ จะเห็นกราฟ (ถ้ามี)
- ✅ Dialog จะแสดงข้อมูล

## ⚠️ สำคัญ
**อย่าลืมลบโค้ดทดสอบออก** เมื่อ Backend แก้ไขเสร็จแล้ว!

## วิธีกลับไปใช้ Backend จริง

ลบ method `_getMockShops()` และแก้ไข `getDashboardShops` กลับเป็น:

```dart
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
    ).timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (!data.containsKey('success') || data['success'] != true) {
        throw Exception('API returned error response');
      }

      final shopsData = data['data']['shops'] as List;
      return shopsData.map((shopJson) => Shop.fromJson(shopJson)).toList();
    } else {
      throw Exception('Failed to load shops: Status ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Error loading shops: $e');
  }
}
```
