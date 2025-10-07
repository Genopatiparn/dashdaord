# 🔧 เปรียบเทียบ Services ในโปรเจค

## 📊 ภาพรวม

โปรเจคนี้มี **3 Services หลัก** ที่ทำงานร่วมกัน:

1. **DashboardService** - สำหรับหน้า Dashboard (ภาพรวม)
2. **DatabaseService** - สำหรับหน้าจัดการข้อมูล (รายละเอียด)
3. **DocumentService** - สำหรับตรวจสอบสถานะเอกสาร

---

## 1️⃣ DashboardService

### 📍 ไฟล์
`lib/services/dashboard_service.dart`

### 🎯 วัตถุประสงค์
ดึงข้อมูลสรุปสำหรับแสดงในหน้า Dashboard (ภาพรวมทั้งหมด)

### 🌐 Base URL
```dart
static const String baseUrl = 'http://localhost:3000/api/dashboard';
```

### 📡 API Endpoints

#### 1. `getSummary()` - สรุปรายวัน
```dart
GET /api/dashboard/daily-summary?date=2025-10-06

Response:
{
  "success": true,
  "data": {
    "date": "2025-10-06",
    "total_shops": 1,
    "total_revenue": 210334,
    "total_expense": 72813,
    "total_profit": 137521,
    "shops": [
      {
        "shop_id": "000",
        "shop_name": "Shop 000",
        "revenue": 210334,
        "expense": 72813,
        "profit": 137521,
        "sales_count": 5
      }
    ]
  }
}
```

**ใช้สำหรับ:**
- แสดงยอดรวมทั้งหมด
- แสดงจำนวนร้านในแต่ละสถานะ
- ไม่ได้ใช้แล้ว (ใช้ getAllShops แทน)

---

#### 2. `getAllShops()` - ข้อมูลร้านทั้งหมด
```dart
GET /api/dashboard/shops?date=2025-10-06

Response:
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
          "272": 210334
        },
        "dailyWithdraws": {
          "60": 178719,
          "272": 72813
        },
        "latestDay": 281
      }
    ]
  }
}
```

**ใช้สำหรับ:**
- ✅ แสดงตารางร้านทั้งหมด
- ✅ คำนวณยอดรวม
- ✅ กรองร้านตามสถานะ
- ✅ แสดงข้อมูลรายวัน

---

#### 3. `getShopDailyData()` - ข้อมูลร้านเฉพาะ
```dart
GET /api/dashboard/shops/SHOP000000

Response:
{
  "success": true,
  "data": {
    "shopId": "SHOP000000",
    "shopName": "Shop 000",
    "annualDeposit": 48474391,
    "annualWithdraw": 37518581,
    "dailyDeposits": { ... },
    "dailyWithdraws": { ... }
  }
}
```

**ใช้สำหรับ:**
- แสดงรายละเอียดร้านเฉพาะ
- ไม่ค่อยได้ใช้ (ใช้ getAllShops แล้วกรองแทน)

---

### 🎨 ใช้ในหน้าไหน
- ✅ `dashboard_page_new.dart` - หน้าหลัก
- ✅ `shop_detail_dialog.dart` - Dialog รายละเอียดร้าน

### 📊 ข้อมูลที่ได้
- ข้อมูลรายวัน (dailyDeposits, dailyWithdraws)
- ข้อมูลรายปี (annualDeposit, annualWithdraw)
- ข้อมูลสรุป (ยอดรวมทั้งหมด)

---

## 2️⃣ DatabaseService

### 📍 ไฟล์
`lib/services/database_service.dart`

### 🎯 วัตถุประสงค์
ดึงข้อมูลรายละเอียดจากฐานข้อมูลสำหรับหน้าจัดการข้อมูล

### 🌐 Base URL
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### 📡 API Endpoints

#### 📦 Purchase APIs (เอกสารซื้อ)

**1. `getPurchases()` - รายการเอกสารซื้อ**
```dart
GET /api/purchases?branch_sync=000&limit=50

Response:
{
  "success": true,
  "data": [
    {
      "doc_no": "PU6810-0022",
      "doc_datetime": "2025-10-15 10:00:00",
      "branch_sync": "000",
      "total_net_amount": 50000,
      "status_cancel": 0
    }
  ]
}
```

**2. `getPurchaseSummary()` - สรุปเอกสารซื้อ**
```dart
GET /api/purchases/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30

Response:
{
  "success": true,
  "data": {
    "total_documents": 567,
    "total_amount": 30000000
  }
}
```

**3. `getPurchaseDetails()` - รายละเอียดเอกสาร**
```dart
GET /api/purchases/000/PU6810-0022/details

Response:
{
  "success": true,
  "data": {
    "header": { ... },
    "items": [ ... ]
  }
}
```

---

#### 🧾 Sale APIs (เอกสารขาย)

**1. `getSales()` - รายการเอกสารขาย**
```dart
GET /api/sales?branch_sync=000&limit=50

Response:
{
  "success": true,
  "data": [
    {
      "doc_no": "CA680930-0002",
      "doc_datetime": "2025-09-30 14:30:00",
      "branch_sync": "000",
      "total_net_amount": 210334,
      "status_cancel": 0
    }
  ]
}
```

**2. `getSaleSummary()` - สรุปเอกสารขาย**
```dart
GET /api/sales/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30

Response:
{
  "success": true,
  "data": {
    "total_documents": 1234,
    "total_amount": 50000000
  }
}
```

**3. `getTopProducts()` - สินค้าขายดี**
```dart
GET /api/sales/top-products?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30

Response:
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM001",
      "item_name": "สินค้า A",
      "total_quantity": 100,
      "total_amount": 50000
    }
  ]
}
```

---

#### 📦 Stock APIs (สต็อก)

**1. `getStockMovements()` - การเคลื่อนไหวสต็อก**
```dart
GET /api/stock/movements?branch_sync=000&limit=50
```

**2. `getStockBalance()` - ยอดคงเหลือ**
```dart
GET /api/stock/balance?branch_sync=000
```

---

#### 💰 Payment APIs (การชำระเงิน)

**1. `getPayments()` - รายการชำระเงิน**
```dart
GET /api/payments?branch_sync=000&limit=50
```

**2. `getPaymentSummary()` - สรุปการชำระเงิน**
```dart
GET /api/payments/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30
```

---

#### 📒 Journal APIs (บัญชี)

**1. `getJournals()` - รายการบัญชี**
```dart
GET /api/journals?branch_sync=000&limit=50
```

**2. `getAccountSummary()` - สรุปบัญชี**
```dart
GET /api/journals/account-summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30
```

---

### 🎨 ใช้ในหน้าไหน
- ✅ `purchase_tab.dart` - แท็บเอกสารซื้อ
- ✅ `sale_tab.dart` - แท็บเอกสารขาย
- ✅ `stock_tab.dart` - แท็บสต็อก
- ✅ `payment_tab.dart` - แท็บการชำระเงิน
- ✅ `journal_tab.dart` - แท็บบัญชี

### 📊 ข้อมูลที่ได้
- รายการเอกสารทั้งหมด
- รายละเอียดแต่ละเอกสาร
- สรุปตามช่วงเวลา
- รายงานต่างๆ

---

## 3️⃣ DocumentService

### 📍 ไฟล์
`lib/services/document_service.dart`

### 🎯 วัตถุประสงค์
ตรวจสอบสถานะเอกสารของร้าน (มีเอกสารครบหรือไม่)

### 🌐 Base URL
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### 📡 API Endpoints

**1. `getDocumentStatus()` - สถานะเอกสารร้านเดียว**
```dart
GET /api/documents/status/SHOP000000?date=2025-10-06

Response:
{
  "success": true,
  "data": {
    "shopId": "SHOP000000",
    "date": "2025-10-06",
    "hasSaleInvoice": true,
    "hasPurchase": true,
    "hasStock": false,
    "hasPayment": true
  }
}
```

**2. `getMultipleDocumentStatus()` - สถานะหลายร้าน**
```dart
POST /api/documents/status/multiple
Body: {
  "shopIds": ["SHOP000000", "SHOP000001"],
  "date": "2025-10-06"
}

Response:
{
  "success": true,
  "data": {
    "SHOP000000": { ... },
    "SHOP000001": { ... }
  }
}
```

---

### 🎨 ใช้ในหน้าไหน
- ✅ `document_status_widget.dart` - Widget แสดงสถานะเอกสาร
- ✅ `shop_detail_dialog.dart` - Dialog รายละเอียดร้าน

### 📊 ข้อมูลที่ได้
- สถานะเอกสารแต่ละประเภท (มี/ไม่มี)
- ใช้แสดงไอคอนสถานะในตาราง

---

## 🔄 ความสัมพันธ์ระหว่าง Services

### ✅ ใช้ร่วมกันได้ไหม?
**ตอบ: ได้ครับ!** แต่ละ Service มีหน้าที่ต่างกัน

```
┌─────────────────────────────────────────────────┐
│           หน้า Dashboard (ภาพรวม)               │
├─────────────────────────────────────────────────┤
│  DashboardService.getAllShops()                 │
│  → ดึงข้อมูลร้านทั้งหมด (รายวัน + รายปี)        │
│                                                  │
│  DocumentService.getMultipleDocumentStatus()    │
│  → ตรวจสอบสถานะเอกสาร                           │
└─────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────┐
│      หน้าจัดการข้อมูล (รายละเอียด)              │
├─────────────────────────────────────────────────┤
│  DatabaseService.getSales()                     │
│  → ดึงรายการเอกสารขาย                           │
│                                                  │
│  DatabaseService.getPurchases()                 │
│  → ดึงรายการเอกสารซื้อ                          │
│                                                  │
│  DatabaseService.getSaleSummary()               │
│  → สรุปยอดขายตามช่วงเวลา                        │
└─────────────────────────────────────────────────┘
```

---

## 📊 ตารางเปรียบเทียบ

| คุณสมบัติ | DashboardService | DatabaseService | DocumentService |
|----------|------------------|-----------------|-----------------|
| **วัตถุประสงค์** | ภาพรวมทั้งหมด | รายละเอียดเอกสาร | สถานะเอกสาร |
| **Base URL** | `/api/dashboard` | `/api` | `/api` |
| **ข้อมูลรายวัน** | ✅ มี | ❌ ไม่มี | ❌ ไม่มี |
| **ข้อมูลรายปี** | ✅ มี | ❌ ไม่มี | ❌ ไม่มี |
| **รายการเอกสาร** | ❌ ไม่มี | ✅ มี | ❌ ไม่มี |
| **รายละเอียดเอกสาร** | ❌ ไม่มี | ✅ มี | ❌ ไม่มี |
| **สถานะเอกสาร** | ❌ ไม่มี | ❌ ไม่มี | ✅ มี |
| **สรุปตามช่วงเวลา** | ❌ ไม่มี | ✅ มี | ❌ ไม่มี |
| **ใช้ในหน้า** | Dashboard | Database Management | ทั้งสองหน้า |

---

## 🎯 แนวทางการใช้งาน

### 1️⃣ หน้า Dashboard (ภาพรวม)

```dart
// ใช้ DashboardService
final shops = await DashboardService.getAllShops(
  selectedDate: DateTime(2025, 10, 6),
);

// ใช้ DocumentService (ถ้าต้องการแสดงสถานะเอกสาร)
final statuses = await DocumentService.getMultipleDocumentStatus(
  shopIds: shops.map((s) => s.shopId).toList(),
  date: DateTime(2025, 10, 6),
);
```

**ผลลัพธ์:**
- ✅ แสดงตารางร้านทั้งหมด
- ✅ แสดงยอดรวม
- ✅ แสดงสถานะเอกสาร (ถ้าต้องการ)

---

### 2️⃣ หน้าจัดการข้อมูล (รายละเอียด)

```dart
// แท็บเอกสารขาย
final sales = await DatabaseService.getSales(
  branchSync: '000',
  limit: 50,
);

final summary = await DatabaseService.getSaleSummary(
  branchSync: '000',
  startDate: '2025-03-01',
  endDate: '2025-09-30',
);

// แท็บเอกสารซื้อ
final purchases = await DatabaseService.getPurchases(
  branchSync: '000',
  limit: 50,
);
```

**ผลลัพธ์:**
- ✅ แสดงรายการเอกสารทั้งหมด
- ✅ แสดงสรุปตามช่วงเวลา
- ✅ ดูรายละเอียดแต่ละเอกสาร

---

### 3️⃣ Dialog รายละเอียดร้าน

```dart
// ใช้ข้อมูลจาก DashboardService (ส่งมาจากหน้า Dashboard)
final shop = shops.firstWhere((s) => s.shopId == 'SHOP000000');

// ใช้ DocumentService (ถ้าต้องการแสดงสถานะเอกสาร)
final status = await DocumentService.getDocumentStatus(
  shop.shopId,
  DateTime(2025, 10, 6),
);
```

**ผลลัพธ์:**
- ✅ แสดงข้อมูลรายวัน
- ✅ แสดงข้อมูลรายปี
- ✅ แสดงสถานะเอกสาร

---

## ⚠️ ข้อควรระวัง

### 1. อย่าผสมข้อมูลจาก 2 Services

```dart
// ❌ ผิด - ผสมข้อมูลจาก 2 แหล่ง
final shops = await DashboardService.getAllShops();
final summary = await DatabaseService.getSaleSummary(); // ไม่ตรงกัน!

// ✅ ถูก - ใช้จากแหล่งเดียว
final shops = await DashboardService.getAllShops();
final deposit = shop.getDailyDeposit(dayOfYear); // ใช้ข้อมูลจาก shops
```

### 2. ตรวจสอบช่วงเวลา

```dart
// ❌ ผิด - ช่วงเวลาไม่ตรงกัน
final shops = await DashboardService.getAllShops(
  selectedDate: DateTime(2025, 10, 6), // วันเดียว
);

final summary = await DatabaseService.getSaleSummary(
  startDate: '2025-03-01',
  endDate: '2025-09-30', // 7 เดือน
);
// ข้อมูลไม่ตรงกัน!

// ✅ ถูก - ช่วงเวลาเดียวกัน
final shops = await DashboardService.getAllShops(
  selectedDate: DateTime(2025, 10, 6),
);

final summary = await DatabaseService.getSaleSummary(
  startDate: '2025-10-06',
  endDate: '2025-10-06', // วันเดียวกัน
);
// ข้อมูลตรงกัน ✅
```

### 3. เลือก Service ที่เหมาะสม

```dart
// ถ้าต้องการภาพรวม → ใช้ DashboardService
final shops = await DashboardService.getAllShops();

// ถ้าต้องการรายละเอียด → ใช้ DatabaseService
final sales = await DatabaseService.getSales();

// ถ้าต้องการสถานะเอกสาร → ใช้ DocumentService
final status = await DocumentService.getDocumentStatus();
```

---

## 🎉 สรุป

### ✅ ใช้ร่วมกันได้
- **DashboardService** + **DocumentService** = หน้า Dashboard
- **DatabaseService** = หน้าจัดการข้อมูล
- แต่ละ Service มีหน้าที่ชัดเจน ไม่ซ้ำซ้อน

### 📊 แนวทางที่ดี
1. ใช้ **DashboardService** สำหรับภาพรวม
2. ใช้ **DatabaseService** สำหรับรายละเอียด
3. ใช้ **DocumentService** สำหรับสถานะเอกสาร
4. อย่าผสมข้อมูลจาก 2 แหล่ง
5. ตรวจสอบช่วงเวลาให้ตรงกัน

### 🎯 ข้อดี
- แยกหน้าที่ชัดเจน
- ง่ายต่อการบำรุงรักษา
- ไม่ซ้ำซ้อน
- ใช้ร่วมกันได้ดี

---

**สร้างเมื่อ:** 6 ตุลาคม 2025  
**อัพเดทล่าสุด:** 6 ตุลาคม 2025
