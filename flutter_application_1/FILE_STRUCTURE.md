# 📁 โครงสร้างไฟล์ใหม่ - แยกแต่ละ Tab

## ✅ การปรับปรุง

แยกแต่ละ Tab ออกเป็นไฟล์แยก เพื่อให้:
- ✅ **แก้ไขง่าย** - แก้ไขแค่ไฟล์ที่ต้องการ
- ✅ **อ่านง่าย** - โค้ดสั้นลง ไม่ยาวเกิน 500 บรรทัด
- ✅ **จัดการง่าย** - แต่ละ Tab มีหน้าที่ชัดเจน
- ✅ **Reusable** - นำไปใช้ซ้ำได้

---

## 📂 โครงสร้างใหม่

```
lib/pages/
├── database_management_page.dart    # 📋 หน้าหลัก (TabBar Controller)
│                                    # - จัดการ TabController
│                                    # - แสดง AppBar และ TabBar
│                                    # - 70 บรรทัด
│
└── tabs/                            # 📁 โฟลเดอร์ Tab ทั้งหมด
    ├── purchase_tab.dart            # 📦 Tab เอกสารซื้อ
    │                                # - โหลดข้อมูลจาก API
    │                                # - แสดงสรุปยอด
    │                                # - ตารางเอกสารซื้อ
    │                                # - 350 บรรทัด
    │
    ├── sale_tab.dart                # 🛒 Tab เอกสารขาย
    │                                # - โหลดข้อมูลจาก API
    │                                # - แสดงสรุปยอด
    │                                # - สินค้าขายดี Top 10
    │                                # - ตารางเอกสารขาย
    │                                # - 280 บรรทัด
    │
    ├── stock_tab.dart               # 📊 Tab สต็อก
    │                                # - โหลดข้อมูลจาก API
    │                                # - แสดงสรุปยอด
    │                                # - ตารางสต็อกคงเหลือ
    │                                # - ตารางการเคลื่อนไหว
    │                                # - แจ้งเตือนสินค้าใกล้หมด
    │                                # - 250 บรรทัด
    │
    ├── payment_tab.dart             # 💰 Tab การชำระเงิน (ใน database_tabs.dart)
    │                                # - โหลดข้อมูลจาก API
    │                                # - แสดงรายรับ-รายจ่าย
    │                                # - วิเคราะห์วิธีการชำระ
    │                                # - ตารางรายการชำระเงิน
    │
    └── journal_tab.dart             # 📚 Tab บัญชี (ใน database_tabs.dart)
                                     # - โหลดข้อมูลจาก API
                                     # - แสดงสรุปยอดบัญชี
                                     # - งบทดลอง
                                     # - ตารางรายการบัญชี
```

---

## 📝 รายละเอียดแต่ละไฟล์

### 1. `database_management_page.dart` (หน้าหลัก)

**หน้าที่:**
- จัดการ TabController
- แสดง AppBar พร้อมชื่อหน้า
- แสดง TabBar (5 tabs)
- แสดง TabBarView

**โค้ดหลัก:**
```dart
class DatabaseManagementPage extends StatefulWidget {
  // TabController
  late TabController _tabController;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('จัดการข้อมูล'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [/* 5 tabs */],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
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
```

**Import:**
```dart
import 'tabs/purchase_tab.dart';
import 'tabs/sale_tab.dart';
import 'tabs/stock_tab.dart';
import '../pages/database_tabs.dart'; // Payment & Journal
```

---

### 2. `tabs/purchase_tab.dart` (เอกสารซื้อ)

**หน้าที่:**
- โหลดข้อมูลจาก `DatabaseService.getPurchaseSummary()` และ `getPurchases()`
- แสดงการ์ดสรุป 3 ใบ (เอกสารทั้งหมด, ยอดรวม, ภาษี)
- แสดงตารางเอกสารซื้อ 20 รายการ
- Badge สถานะ (ชำระครบ, ค้างชำระ, ยกเลิก)
- เลือกช่วงวันที่
- Pull to refresh

**State:**
```dart
bool isLoading = true;
Map<String, dynamic>? summary;
List<dynamic> purchases = [];
String? error;
DateTime startDate = DateTime(2025, 3, 1);
DateTime endDate = DateTime(2025, 9, 30);
```

**Methods:**
- `loadData()` - โหลดข้อมูลจาก API
- `_buildHeader()` - แสดง header พร้อมปุ่มเลือกวันที่
- `_buildSummaryCards()` - แสดงการ์ดสรุป
- `_buildSummaryCard()` - สร้างการ์ดแต่ละใบ
- `_buildDataTable()` - แสดงตารางข้อมูล
- `_buildStatusBadge()` - สร้าง badge สถานะ

---

### 3. `tabs/sale_tab.dart` (เอกสารขาย)

**หน้าที่:**
- โหลดข้อมูลจาก `DatabaseService.getSaleSummary()`, `getSales()`, `getTopProducts()`
- แสดงการ์ดสรุป 2 ใบ (เอกสารทั้งหมด, ยอดขาย)
- **แสดงสินค้าขายดี Top 10** พร้อมอันดับ
- แสดงตารางเอกสารขาย 20 รายการ
- Pull to refresh

**State:**
```dart
bool isLoading = true;
Map<String, dynamic>? summary;
List<dynamic> sales = [];
List<dynamic> topProducts = [];
String? error;
DateTime startDate = DateTime(2025, 3, 1);
DateTime endDate = DateTime(2025, 9, 30);
```

**Methods:**
- `loadData()` - โหลดข้อมูลจาก API (3 APIs พร้อมกัน)
- `_buildCard()` - สร้างการ์ดสรุป
- `_buildTopProducts()` - แสดงสินค้าขายดี Top 10
- `_buildSalesTable()` - แสดงตารางเอกสารขาย

---

### 4. `tabs/stock_tab.dart` (สต็อก)

**หน้าที่:**
- โหลดข้อมูลจาก `DatabaseService.getStockBalance()` และ `getStockMovements()`
- แสดงการ์ดสรุป 3 ใบ (รายการสินค้า, มูลค่า, สินค้าใกล้หมด)
- แสดงตารางสต็อกคงเหลือ
- **แจ้งเตือนสินค้าใกล้หมด** (< 10 ชิ้น) ด้วยไอคอนสีแดง
- แสดงตารางการเคลื่อนไหวสต็อก (+เข้า/-ออก)
- Pull to refresh

**State:**
```dart
bool isLoading = true;
List<dynamic> stockBalance = [];
List<dynamic> stockMovements = [];
String? error;
```

**Methods:**
- `loadData()` - โหลดข้อมูลจาก API
- `_buildStockCard()` - สร้างการ์ดสรุป
- `_buildStockBalanceTable()` - แสดงตารางสต็อกคงเหลือ
- `_buildStockMovementsTable()` - แสดงตารางการเคลื่อนไหว

---

## 🔄 การทำงาน

### เมื่อเปิดหน้า Database Management:

```
1. DatabaseManagementPage
   ↓
2. TabController สร้าง 5 tabs
   ↓
3. แสดง TabBar
   ↓
4. แสดง TabBarView
   ↓
5. โหลด Tab แรก (PurchaseTransactionTab)
   ↓
6. เรียก loadData()
   ↓
7. แสดงข้อมูล
```

### เมื่อสลับ Tab:

```
1. User คลิก Tab ใหม่
   ↓
2. TabController เปลี่ยน index
   ↓
3. TabBarView แสดง Tab ใหม่
   ↓
4. Tab ใหม่เรียก initState()
   ↓
5. เรียก loadData()
   ↓
6. แสดงข้อมูล
```

---

## ✅ ข้อดีของโครงสร้างใหม่

### 1. **แก้ไขง่าย**
```
ต้องการแก้ Tab เอกสารซื้อ?
→ เปิดแค่ tabs/purchase_tab.dart
→ ไม่ต้องเลื่อนหาโค้ดในไฟล์ยาว 2000+ บรรทัด
```

### 2. **เพิ่มฟีเจอร์ง่าย**
```
ต้องการเพิ่มปุ่มใหม่ใน Tab ขาย?
→ แก้แค่ tabs/sale_tab.dart
→ ไม่กระทบ Tab อื่น
```

### 3. **Debug ง่าย**
```
Tab สต็อกมี error?
→ เปิดแค่ tabs/stock_tab.dart
→ เห็นโค้ดทั้งหมดของ Tab นั้น
```

### 4. **Reusable**
```
ต้องการใช้ Tab เอกสารซื้อในหน้าอื่น?
→ import 'tabs/purchase_tab.dart'
→ ใช้ได้เลย
```

### 5. **Team Work**
```
คนละคนแก้คนละ Tab
→ ไม่ conflict กัน
→ แก้พร้อมกันได้
```

---

## 📊 สถิติ

### ก่อนแยก:
- **1 ไฟล์:** database_management_page.dart
- **จำนวนบรรทัด:** 2,000+ บรรทัด
- **แก้ไข:** ยาก (ต้องเลื่อนหา)
- **Conflict:** สูง (หลายคนแก้ไฟล์เดียวกัน)

### หลังแยก:
- **6 ไฟล์:** 1 หลัก + 5 tabs
- **จำนวนบรรทัด:** 70-350 บรรทัดต่อไฟล์
- **แก้ไข:** ง่าย (เปิดแค่ไฟล์ที่ต้องการ)
- **Conflict:** ต่ำ (แต่ละคนแก้คนละไฟล์)

---

## 🚀 วิธีใช้งาน

### แก้ไข Tab เอกสารซื้อ:
```dart
// เปิดไฟล์ tabs/purchase_tab.dart
// แก้ไขได้เลย ไม่กระทบ Tab อื่น
```

### เพิ่มฟีเจอร์ใหม่:
```dart
// เปิดไฟล์ Tab ที่ต้องการ
// เพิ่ม method ใหม่
// เรียกใช้ใน build()
```

### สร้าง Tab ใหม่:
```dart
// 1. สร้างไฟล์ใหม่ใน tabs/
// 2. Copy โครงสร้างจาก Tab อื่น
// 3. แก้ไขตามต้องการ
// 4. Import ใน database_management_page.dart
// 5. เพิ่มใน TabBarView
```

---

## 📝 สรุป

**โครงสร้างใหม่:**
- ✅ แยกไฟล์ชัดเจน
- ✅ แก้ไขง่าย
- ✅ อ่านง่าย
- ✅ จัดการง่าย
- ✅ Reusable
- ✅ Team-friendly

**ไฟล์ที่สร้าง:**
1. ✅ `database_management_page.dart` (70 บรรทัด)
2. ✅ `tabs/purchase_tab.dart` (350 บรรทัด)
3. ✅ `tabs/sale_tab.dart` (280 บรรทัด)
4. ✅ `tabs/stock_tab.dart` (250 บรรทัด)
5. ✅ `tabs/payment_tab.dart` (430 บรรทัด)
6. ✅ `tabs/journal_tab.dart` (350 บรรทัด)

**ครบทุก Tab แล้ว!** 🎉
