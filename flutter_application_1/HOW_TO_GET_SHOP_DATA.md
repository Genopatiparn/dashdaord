# 📘 วิธีการดึงข้อมูลจาก Shop Model

## ⚠️ ข้อสำคัญ

**Shop model ไม่มี property `dailyRevenue` โดยตรง!**

ต้องใช้ **methods** เพื่อดึงข้อมูลรายวันครับ

---

## 🏗️ โครงสร้าง Shop Model

### Properties ที่มี:

```dart
class Shop {
  final String shopId;                    // รหัสร้าน
  final String shopName;                  // ชื่อร้าน
  final double annualDeposit;             // รายรับรายปี
  final double annualWithdraw;            // รายจ่ายรายปี
  final Map<int, double> dailyDeposits;   // รายรับรายวัน (1-365)
  final Map<int, double> dailyWithdraws;  // รายจ่ายรายวัน (1-365)
  
  // สถานะเอกสาร
  final String? documentPeriod;
  final bool? hasRevenueDoc;
  final bool? hasExpenseDoc;
  final bool? hasProfitDoc;
  // ...
}
```

---

## ✅ วิธีที่ถูกต้อง

### 1. ดึงรายรับรายวัน (Daily Revenue)

```dart
// ❌ ผิด - ไม่มี property นี้
double revenue = shop.dailyRevenue;

// ✅ ถูก - ใช้ method
int dayOfYear = 288;  // วันที่ 288 ของปี
double revenue = shop.getDailyDeposit(dayOfYear);
```

### 2. ดึงรายจ่ายรายวัน (Daily Expense)

```dart
// ❌ ผิด - ไม่มี property นี้
double expense = shop.dailyExpense;

// ✅ ถูก - ใช้ method
int dayOfYear = 288;
double expense = shop.getDailyWithdraw(dayOfYear);
```

### 3. คำนวณกำไรรายวัน (Daily Profit)

```dart
// ❌ ผิด
double profit = shop.dailyProfit;

// ✅ ถูก - วิธีที่ 1: ใช้ method
int dayOfYear = 288;
double profit = shop.getDailyProfit(dayOfYear);

// ✅ ถูก - วิธีที่ 2: คำนวณเอง
double revenue = shop.getDailyDeposit(dayOfYear);
double expense = shop.getDailyWithdraw(dayOfYear);
double profit = revenue - expense;
```

---

## 📅 การแปลง DateTime เป็น Day of Year

### วิธีที่ 1: คำนวณเอง

```dart
DateTime selectedDate = DateTime(2025, 10, 15);
int dayOfYear = selectedDate.difference(
  DateTime(selectedDate.year, 1, 1)
).inDays + 1;

// dayOfYear = 288 (วันที่ 15 ตุลาคม)

double revenue = shop.getDailyDeposit(dayOfYear);
```

### วิธีที่ 2: ใช้ method ที่รับ DateTime

```dart
DateTime selectedDate = DateTime(2025, 10, 15);

// ใช้ method ที่รับ DateTime โดยตรง
double revenue = shop.getDailyDepositByDate(selectedDate);
double expense = shop.getDailyWithdrawByDate(selectedDate);
double profit = shop.getDailyProfitByDate(selectedDate);
```

---

## 📊 ตัวอย่างการใช้งานจริง

### ตัวอย่างที่ 1: แสดงข้อมูลในตาราง

```dart
// ในหน้า Dashboard
for (var shop in shops) {
  // เลือกวันที่
  DateTime selectedDate = DateTime.now();
  
  // ดึงข้อมูลรายวัน
  double dailyRevenue = shop.getDailyDepositByDate(selectedDate);
  double dailyExpense = shop.getDailyWithdrawByDate(selectedDate);
  double dailyProfit = shop.getDailyProfitByDate(selectedDate);
  
  // แสดงในตาราง
  DataRow(
    cells: [
      DataCell(Text(shop.shopName)),
      DataCell(Text('฿${formatNumber(dailyRevenue)}')),
      DataCell(Text('฿${formatNumber(dailyExpense)}')),
      DataCell(Text('฿${formatNumber(dailyProfit)}')),
    ],
  );
}
```

### ตัวอย่างที่ 2: กรองร้านตามกำไร

```dart
DateTime selectedDate = DateTime.now();

// กรองร้านที่กำไรเกิน 1.8M
List<Shop> onTargetShops = shops.where((shop) {
  double profit = shop.getDailyProfitByDate(selectedDate);
  return profit >= 1800000;
}).toList();

// กรองร้านที่กำไร 1.5-1.8M
List<Shop> belowTargetShops = shops.where((shop) {
  double profit = shop.getDailyProfitByDate(selectedDate);
  return profit >= 1500000 && profit < 1800000;
}).toList();

// กรองร้านที่กำไรต่ำกว่า 1.5M
List<Shop> poorShops = shops.where((shop) {
  double profit = shop.getDailyProfitByDate(selectedDate);
  return profit < 1500000;
}).toList();
```

### ตัวอย่างที่ 3: คำนวณยอดรวม

```dart
DateTime selectedDate = DateTime.now();

// คำนวณรายรับรวมทั้งหมด
double totalRevenue = shops.fold<double>(0, (sum, shop) {
  return sum + shop.getDailyDepositByDate(selectedDate);
});

// คำนวณรายจ่ายรวมทั้งหมด
double totalExpense = shops.fold<double>(0, (sum, shop) {
  return sum + shop.getDailyWithdrawByDate(selectedDate);
});

// คำนวณกำไรรวม
double totalProfit = totalRevenue - totalExpense;
```

---

## 🔍 ใช้กับ DailyShopData

**DailyShopData** มี properties โดยตรง (ไม่ต้องใช้ method):

```dart
class DailyShopData {
  final String shopId;
  final String shopName;
  final double dailyRevenue;    // ✅ มี property นี้
  final double dailyExpense;    // ✅ มี property นี้
  final double dailyProfit;     // ✅ มี property นี้
  // ...
}

// ใช้งาน
DailyShopData shopData = ...;
double revenue = shopData.dailyRevenue;  // ✅ ใช้ได้เลย
double expense = shopData.dailyExpense;  // ✅ ใช้ได้เลย
double profit = shopData.dailyProfit;    // ✅ ใช้ได้เลย
```

---

## 📋 สรุป Methods ที่มีใน Shop

### Methods สำหรับดึงข้อมูลรายวัน:

```dart
// ใช้ day of year (1-365)
double getDailyDeposit(int day)
double getDailyWithdraw(int day)
double getDailyProfit(int day)

// ใช้ DateTime
double getDailyDepositByDate(DateTime date)
double getDailyWithdrawByDate(DateTime date)
double getDailyProfitByDate(DateTime date)
```

### Properties สำหรับข้อมูลรายปี:

```dart
double annualDeposit    // รายรับรายปี
double annualWithdraw   // รายจ่ายรายปี
double annualProfit     // กำไรรายปี (getter)
```

### Helper Methods:

```dart
int latestDay           // วันล่าสุดที่มีข้อมูล
bool hasAnyDocument     // มีเอกสารอย่างน้อย 1 ชิ้น
bool hasAllDocuments    // มีเอกสารครบทั้ง 3 ชิ้น
int documentCount       // จำนวนเอกสารที่มี
```

---

## 🐛 แก้ไข Code ที่ผิด

### ❌ Code ที่ผิด:

```dart
for (var shop in shops) {
  double dailyRevenue = shop.dailyRevenue;    // ❌ Error!
  double dailyExpense = shop.dailyExpense;    // ❌ Error!
  double dailyProfit = shop.dailyProfit;      // ❌ Error!
}
```

### ✅ Code ที่ถูก:

```dart
DateTime selectedDate = DateTime.now();

for (var shop in shops) {
  double dailyRevenue = shop.getDailyDepositByDate(selectedDate);   // ✅
  double dailyExpense = shop.getDailyWithdrawByDate(selectedDate);  // ✅
  double dailyProfit = shop.getDailyProfitByDate(selectedDate);     // ✅
}
```

หรือ

```dart
int dayOfYear = 288;  // วันที่ 15 ตุลาคม

for (var shop in shops) {
  double dailyRevenue = shop.getDailyDeposit(dayOfYear);   // ✅
  double dailyExpense = shop.getDailyWithdraw(dayOfYear);  // ✅
  double dailyProfit = shop.getDailyProfit(dayOfYear);     // ✅
}
```

---

## 💡 Tips

1. **ใช้ `getDailyDepositByDate()`** ถ้ามี DateTime
2. **ใช้ `getDailyDeposit(day)`** ถ้ามี day of year
3. **DailyShopData** มี properties โดยตรง ไม่ต้องใช้ method
4. **Shop** ต้องใช้ methods เสมอ

---

## 🎯 สรุป

| Model | รายรับ | รายจ่าย | กำไร |
|-------|--------|---------|------|
| **Shop** | `getDailyDeposit(day)` หรือ `getDailyDepositByDate(date)` | `getDailyWithdraw(day)` หรือ `getDailyWithdrawByDate(date)` | `getDailyProfit(day)` หรือ `getDailyProfitByDate(date)` |
| **DailyShopData** | `dailyRevenue` | `dailyExpense` | `dailyProfit` |

---

**หวังว่าจะเข้าใจแล้วนะครับ! 📊**
