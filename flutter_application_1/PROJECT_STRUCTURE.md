# โครงสร้างโปรเจค - Accounting Firm Dashboard

## 📁 โครงสร้างไฟล์

```
lib/
├── main.dart                          # จุดเริ่มต้นของแอป
├── models/                            # Data Models
│   ├── dashboard_models.dart          # Models สำหรับ Dashboard (Shop, DashboardSummary, etc.)
│   └── document_status_model.dart     # Models สำหรับสถานะเอกสาร
├── pages/                             # หน้าจอต่างๆ
│   ├── dashboard_page_new.dart        # หน้า Dashboard หลัก
│   ├── database_management_page.dart  # หน้าจัดการฐานข้อมูล
│   └── tabs/                          # แท็บต่างๆ ในหน้าจัดการข้อมูล
│       ├── journal_tab.dart           # แท็บบัญชี
│       ├── payment_tab.dart           # แท็บการชำระเงิน
│       ├── purchase_tab.dart          # แท็บเอกสารซื้อ
│       ├── sale_tab.dart              # แท็บเอกสารขาย
│       └── stock_tab.dart             # แท็บสต็อก
├── services/                          # Services สำหรับเชื่อมต่อ API
│   └── api_service.dart               # Service หลักสำหรับเรียก API
├── utils/                             # Utilities
│   └── number_formatter.dart          # ฟังก์ชันจัดรูปแบบตัวเลข
└── widgets/                           # Widgets ที่ใช้ซ้ำ
    ├── document_status_widget.dart    # Widget แสดงสถานะเอกสาร
    ├── pagination_controls.dart       # Widget สำหรับ Pagination
    ├── performance_cards.dart         # Widget การ์ดแสดงประสิทธิภาพ
    └── shop_detail_dialog.dart        # Dialog แสดงรายละเอียดร้าน (รองรับวัน/เดือน/ปี)
```

## 🎯 ฟีเจอร์หลัก

### 1. Dashboard (หน้าหลัก)
- แสดงสรุปข้อมูลรายรับ-รายจ่าย-กำไร
- การ์ดแสดงจำนวนร้านตามประสิทธิภาพ (เกิน 1.8M, 1.5M-1.8M, ต่ำกว่า 1.5M)
- ตารางแสดงรายชื่อร้านพร้อมข้อมูลรายวัน
- เลือกวันที่ดูข้อมูล
- Pagination สำหรับตาราง
- กรองข้อมูลตามการ์ด

### 2. Shop Detail Dialog
- แสดงรายละเอียดร้านแบบละเอียด
- **ปุ่มเลือกโหมดดูข้อมูล: วัน / เดือน / ปี**
- แสดงเงินเข้า-เงินออก-กำไร ตามโหมดที่เลือก
- แสดงสถานะเอกสาร (เฉพาะโหมดวัน)
- เลือกวันที่ดูข้อมูล

### 3. Database Management (จัดการข้อมูล)
- เอกสารซื้อ (Purchase)
- เอกสารขาย (Sale)
- สต็อก (Stock)
- การชำระเงิน (Payment)
- บัญชี (Journal)

## 🔌 API Integration

### ApiService
รวม Service ทั้งหมดไว้ที่เดียว:
- `getDashboardSummary()` - ดึงข้อมูลสรุป Dashboard
- `getDashboardShops()` - ดึงข้อมูลร้านค้าทั้งหมด

### API Endpoints
```
GET /api/dashboard/summary?date=YYYY-MM-DD
GET /api/dashboard/shops?date=YYYY-MM-DD
```

## 🎨 Design System

### สีหลัก
- **Primary Green**: `#10B981` - สีหลักของแอป
- **Background**: `#F1F5F9` - สีพื้นหลัง
- **Text Dark**: `#1F2937` - สีข้อความหลัก
- **Text Gray**: `#6B7280` - สีข้อความรอง

### Typography
- **Header**: 24px, Bold
- **Title**: 20px, Bold
- **Body**: 16px, Regular
- **Caption**: 14px, Regular

## 📊 Data Models

### Shop
```dart
{
  shopId: String
  shopName: String
  annualDeposit: double
  annualWithdraw: double
  dailyDeposits: Map<int, double>  // day of year -> amount
  dailyWithdraws: Map<int, double> // day of year -> amount
  latestDay: int
}
```

### DashboardSummary
```dart
{
  totalRevenue: double
  totalExpense: double
  totalProfit: double
  shopCount: int
}
```

## 🚀 การรันโปรเจค

```bash
# ติดตั้ง dependencies
flutter pub get

# รันแอป
flutter run

# หรือใช้ batch file
run_app.bat
```

## 📝 หมายเหตุ

- ใช้ Flutter 3.x
- รองรับภาษาไทย (Locale: th_TH)
- ใช้ Material Design 3
- API Backend: http://localhost:3000

## 🔧 Configuration

### pubspec.yaml
- `http`: สำหรับเรียก API
- `intl`: สำหรับจัดรูปแบบวันที่และตัวเลข
- `flutter_localizations`: สำหรับรองรับภาษาไทย

---

**Last Updated**: 2025-10-07
**Version**: 2.0
