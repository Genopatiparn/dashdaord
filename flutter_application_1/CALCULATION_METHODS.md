# 📊 วิธีการคำนวณในระบบ Dashboard

## 🎯 ภาพรวม

ระบบคำนวณข้อมูลทางการเงินจาก **2 แหล่งข้อมูลหลัก**:

1. **API** - ข้อมูลจาก Backend (ClickHouse Database)
2. **Shop Model** - ข้อมูลที่ประมวณผลแล้วใน Flutter App

---

## 1️⃣ การดึงข้อมูลจาก API

### API Endpoint ที่ใช้:

```
GET /api/dashboard/shops?date=2025-10-06
```

### Response Format:

```json
{
  "success": true,
  "data": {
    "shops": [
      {
        "shopId": "SHOP000000",
        "shopName": "Shop 000",
        "annualDeposit": 48474391,
        "annualWithdraw": 37518581,
        "dailyDeposits": {
          "60": 354328,
          "61": 125075,
          "272": 210334
        },
        "dailyWithdraws": {
          "60": 178719,
          "61": 47331,
          "272": 72813
        },
        "latestDay": 281
      }
    ]
  }
}
```

### คำอธิบาย:

- **shopId**: รหัสร้าน (SHOP + 6 หลัก)
- **annualDeposit**: รายรับรวมทั้งปี (บาท)
- **annualWithdraw**: รายจ่ายรวมทั้งปี (บาท)
- **dailyDeposits**: รายรับรายวัน (key = day of year, value = จำนวนเงิน)
- **dailyWithdraws**: รายจ่ายรายวัน (key = day of year, value = จำนวนเงิน)
- **latestDay**: วันล่าสุดที่มีข้อมูล (1-365)

---

## 2️⃣ การแปลงข้อมูลใน Flutter

### ขั้นตอนที่ 1: แปลง JSON เป็น Shop Model

```dart
// ใน dashboard_service.dart

// แปลง dailyDeposits จาก Map<String, dynamic> เป็น Map<int, double>
Map<int, double> dailyDeposits = {};
if (shopData['dailyDeposits'] is Map) {
  final deposits = shopData['dailyDeposits'] as Map;
  deposits.forEach((key, value) {
    final dayOfYear = int.tryParse(key.toString());
    if (dayOfYear != null) {
      dailyDeposits[dayOfYear] = (value ?? 0).toDouble();
    }
  });
}

// สร้าง Shop object
final shop = Shop(
  shopId: shopData['shopId'],
  shopName: shopData['shopName'],
  annualDeposit: (shopData['annualDeposit'] ?? 0).toDouble(),
  annualWithdraw: (shopData['annualWithdraw'] ?? 0).toDouble(),
  dailyDeposits: dailyDeposits,
  dailyWithdraws: dailyWithdraws,
);
```

### ขั้นตอนที่ 2: คำนวณ Day of Year

```dart
// แปลงวันที่เป็น day of year (1-365)
DateTime selectedDate = DateTime(2025, 10, 6);
int dayOfYear = selectedDate.difference(
  DateTime(selectedDate.year, 1, 1)
).inDays + 1;

// ตัวอย่าง:
// 1 มกราคม = 1
// 15 ตุลาคม = 288
// 31 ธันวาคม = 365
```

---

## 3️⃣ การคำนวณรายรับ รายจ่าย กำไร

### สูตรหลัก:

```
รายรับรายวัน (Daily Revenue) = dailyDeposits[dayOfYear]
รายจ่ายรายวัน (Daily Expense) = dailyWithdraws[dayOfYear]
กำไรรายวัน (Daily Profit) = รายรับรายวัน - รายจ่ายรายวัน

รายรับรายปี (Annual Revenue) = annualDeposit
รายจ่ายรายปี (Annual Expense) = annualWithdraw
กำไรรายปี (Annual Profit) = รายรับรายปี - รายจ่ายรายปี
```

### ใน Flutter Code:

```dart
// ดึงข้อมูลรายวัน
int dayOfYear = 272; // วันที่ 28 กันยายน

double dailyRevenue = shop.getDailyDeposit(dayOfYear);
// = dailyDeposits[272] = 210334

double dailyExpense = shop.getDailyWithdraw(dayOfYear);
// = dailyWithdraws[272] = 72813

double dailyProfit = dailyRevenue - dailyExpense;
// = 210334 - 72813 = 137521

// ดึงข้อมูลรายปี
double annualRevenue = shop.annualDeposit;
// = 48474391

double annualExpense = shop.annualWithdraw;
// = 37518581

double annualProfit = annualRevenue - annualExpense;
// = 48474391 - 37518581 = 10955810
```

---

## 4️⃣ การคำนวณยอดรวมทั้งหมด

### สำหรับหลายร้าน:

```dart
// ใน dashboard_page_new.dart

int selectedDay = 272; // วันที่เลือก
double totalRevenue = 0;
double totalExpense = 0;

// วนลูปคำนวณทุกร้าน
for (var shop in shops) {
  totalRevenue += shop.getDailyDeposit(selectedDay);
  totalExpense += shop.getDailyWithdraw(selectedDay);
}

double totalProfit = totalRevenue - totalExpense;

// ตัวอย่าง (1 ร้าน):
// totalRevenue = 210334
// totalExpense = 72813
// totalProfit = 137521
```

---

## 5️⃣ การจัดการกรณีไม่มีข้อมูล

### ปัญหา: วันที่เลือกไม่มีข้อมูล

```dart
// ตรวจสอบว่ามีข้อมูลหรือไม่
int selectedDay = 279; // วันที่ 6 ตุลาคม
double revenue = shop.getDailyDeposit(selectedDay);
// = 0 (ไม่มีข้อมูล)

// แก้ไข: ใช้วันล่าสุดที่มีข้อมูล
if (revenue == 0 || selectedDay > shop.latestDay) {
  selectedDay = shop.latestDay; // = 281
  revenue = shop.getDailyDeposit(selectedDay);
  // = 7432 (มีข้อมูล)
}
```

### ใน Code:

```dart
// ใน dashboard_page_new.dart (บรรทัด 97-107)

int selectedDayOfYear = selectedDate.difference(
  DateTime(selectedDate.year, 1, 1)
).inDays + 1;

// ถ้าวันที่เลือกไม่มีข้อมูล ให้ใช้วันล่าสุด
if (shopsData.isNotEmpty) {
  final latestDay = shopsData.first.latestDay;
  if (selectedDayOfYear > latestDay || 
      shopsData.first.getDailyDeposit(selectedDayOfYear) == 0) {
    print('⚠️ Day $selectedDayOfYear has no data, using latest day: $latestDay');
    selectedDayOfYear = latestDay;
    selectedDay = latestDay;
  }
}
```

---

## 6️⃣ การแสดงผลในตาราง

### ใน DataTable:

```dart
// ใน dashboard_page_new.dart (บรรทัด 1390-1395)

rows: paginatedShops.map((shop) {
  // ดึงข้อมูลรายวัน
  final dailyDeposit = shop.getDailyDeposit(selectedDay);
  final dailyWithdraw = shop.getDailyWithdraw(selectedDay);
  final dailyNet = dailyDeposit - dailyWithdraw;
  
  // ดึงข้อมูลรายปี
  final annualProfit = shop.annualDeposit - shop.annualWithdraw;
  
  return DataRow(
    cells: [
      DataCell(Text(shop.shopName)),
      DataCell(Text('฿${formatNumber(dailyDeposit)}')),    // รายรับรายวัน
      DataCell(Text('฿${formatNumber(dailyWithdraw)}')),   // รายจ่ายรายวัน
      DataCell(Text('฿${formatNumber(dailyNet)}')),        // ยอดสุทธิรายวัน
      DataCell(Text('฿${formatNumber(annualProfit)}')),    // กำไรรวมปี
    ],
  );
}).toList();
```

---

## 7️⃣ การคำนวณสถานะ

### เกณฑ์การประเมิน:

```dart
const double TARGET_EXCELLENT = 1800000;  // >= 1.8M
const double TARGET_WARNING = 1500000;    // >= 1.5M

String calculateStatus(double dailyProfit) {
  if (dailyProfit >= TARGET_EXCELLENT) {
    return 'ON TARGET';        // สีแดง
  } else if (dailyProfit >= TARGET_WARNING) {
    return 'BELOW TARGET';     // สีเหลือง
  } else {
    return 'POOR/ABNORMAL';    // สีเขียว
  }
}
```

### การนับจำนวนร้านตามสถานะ:

```dart
// ใน dashboard_page_new.dart (บรรทัด 130-150)

int onTargetCount = 0;      // >= 1.8M
int belowTargetCount = 0;   // 1.5M - 1.8M
int poorAbnormalCount = 0;  // < 1.5M

for (var shop in shops) {
  final dailyProfit = shop.getDailyProfit(selectedDay);
  
  if (dailyProfit >= 1800000) {
    onTargetCount++;
  } else if (dailyProfit >= 1500000) {
    belowTargetCount++;
  } else {
    poorAbnormalCount++;
  }
}
```

---

## 8️⃣ ตัวอย่างการคำนวณจริง

### ข้อมูลจาก API:

```json
{
  "shopId": "SHOP000000",
  "shopName": "Shop 000",
  "annualDeposit": 48474391,
  "annualWithdraw": 37518581,
  "dailyDeposits": {
    "272": 210334
  },
  "dailyWithdraws": {
    "272": 72813
  }
}
```

### การคำนวณ:

```dart
// 1. เลือกวันที่ 28 กันยายน 2025
DateTime selectedDate = DateTime(2025, 9, 28);
int dayOfYear = 272;

// 2. ดึงข้อมูลรายวัน
double dailyRevenue = shop.getDailyDeposit(272);
// = 210334 บาท

double dailyExpense = shop.getDailyWithdraw(272);
// = 72813 บาท

double dailyProfit = dailyRevenue - dailyExpense;
// = 210334 - 72813 = 137521 บาท

// 3. ดึงข้อมูลรายปี
double annualRevenue = shop.annualDeposit;
// = 48474391 บาท

double annualExpense = shop.annualWithdraw;
// = 37518581 บาท

double annualProfit = annualRevenue - annualExpense;
// = 48474391 - 37518581 = 10955810 บาท

// 4. ประเมินสถานะ
String status = calculateStatus(dailyProfit);
// = 'POOR/ABNORMAL' (เพราะ 137521 < 1500000)
```

### ผลลัพธ์ที่แสดงในตาราง:

| ชื่อร้านค้า | รายรับรายวัน | รายจ่ายรายวัน | ยอดสุทธิรายวัน | กำไรรวมปี | สถานะ |
|------------|-------------|--------------|---------------|-----------|-------|
| Shop 000 | ฿210,334 | ฿72,813 | ฿137,521 | ฿10,955,810 | 🟢 |

---

## 9️⃣ สรุปสูตรทั้งหมด

### รายวัน (Daily):
```
รายรับรายวัน = dailyDeposits[dayOfYear]
รายจ่ายรายวัน = dailyWithdraws[dayOfYear]
กำไรรายวัน = รายรับรายวัน - รายจ่ายรายวัน
```

### รายปี (Annual):
```
รายรับรายปี = annualDeposit
รายจ่ายรายปี = annualWithdraw
กำไรรายปี = รายรับรายปี - รายจ่ายรายปี
```

### ยอดรวม (Total):
```
รายรับรวม = SUM(shop.getDailyDeposit(day)) for all shops
รายจ่ายรวม = SUM(shop.getDailyWithdraw(day)) for all shops
กำไรรวม = รายรับรวม - รายจ่ายรวม
```

### สถานะ (Status):
```
>= 1,800,000 บาท → ON TARGET (แดง)
1,500,000 - 1,799,999 บาท → BELOW TARGET (เหลือง)
< 1,500,000 บาท → POOR/ABNORMAL (เขียว)
```

---

## 🔟 ไฟล์ที่เกี่ยวข้อง

### Backend (API):
- ไม่มีในโปรเจคนี้ (อยู่ใน Backend Server แยก)

### Frontend (Flutter):
- `lib/services/dashboard_service.dart` - ดึงข้อมูลจาก API
- `lib/models/dashboard_models.dart` - Shop Model และ methods
- `lib/pages/dashboard_page_new.dart` - คำนวณและแสดงผล
- `lib/utils/number_formatter.dart` - จัดรูปแบบตัวเลข

---

## 📝 หมายเหตุ

1. **Day of Year** เริ่มจาก 1 (1 มกราคม) ถึง 365 (31 ธันวาคม)
2. **ถ้าไม่มีข้อมูลในวันที่เลือก** จะใช้วันล่าสุดที่มีข้อมูล (latestDay)
3. **ข้อมูลจาก API** อาจไม่มีทุกวัน (มีเฉพาะวันที่มีธุรกรรม)
4. **การคำนวณทำใน Flutter** ไม่ใช่ใน Backend

---

**สร้างเมื่อ:** 6 ตุลาคม 2025  
**อัพเดทล่าสุด:** 6 ตุลาคม 2025
