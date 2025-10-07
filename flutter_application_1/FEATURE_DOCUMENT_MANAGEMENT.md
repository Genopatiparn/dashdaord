# ฟีเจอร์: ระบบจัดการเอกสาร

## 📋 ภาพรวม
ระบบจัดการเอกสารทางบัญชีที่ช่วยให้ผู้ใช้สามารถอัพโหลดและตรวจสอบสถานะเอกสารของแต่ละร้านค้าได้

---

## 1️⃣ การเพิ่มเอกสารใหม่

### คำอธิบาย
ฟีเจอร์นี้ช่วยให้ผู้ใช้สามารถอัพโหลดเอกสารทางบัญชีได้ โดยมีตัวเลือกให้เลือกประเภทการส่งเอกสาร (รายวัน/รายสัปดาห์) และอัพโหลดเอกสาร 3 ประเภท:
- 📈 **รายรับ** (สีเขียว)
- 📉 **รายจ่าย** (สีแดง)  
- 💰 **กำไร** (สีน้ำเงิน)

### วิธีการใช้งาน

#### เข้าถึงฟีเจอร์
1. จากหน้า Dashboard คลิกที่ไอคอนเมนู (☰) ที่มุมขวาบน
2. เลือก "เพิ่มเอกสารใหม่"

#### เลือกประเภทการส่ง
- **รายวัน**: สำหรับส่งเอกสารทุกวัน
- **รายสัปดาห์**: สำหรับส่งเอกสารทุกสัปดาห์

#### อัพโหลดเอกสาร
หลังจากเลือกประเภทการส่งแล้ว จะแสดงส่วนอัพโหลดเอกสาร 3 ประเภท:

1. **รายรับ** - คลิก "เลือกไฟล์" เพื่ออัพโหลดเอกสารรายรับ
2. **รายจ่าย** - คลิก "เลือกไฟล์" เพื่ออัพโหลดเอกสารรายจ่าย
3. **กำไร** - คลิก "เลือกไฟล์" เพื่ออัพโหลดเอกสารกำไร

#### บันทึกเอกสาร
- เมื่ออัพโหลดครบทั้ง 3 ประเภทแล้ว ปุ่ม "บันทึกเอกสาร" จะเปิดใช้งาน
- คลิกปุ่มเพื่อบันทึกเอกสารทั้งหมด

### ไฟล์ที่รองรับ
- PDF (.pdf)
- Microsoft Word (.doc, .docx)
- Microsoft Excel (.xls, .xlsx)
- รูปภาพ (.jpg, .jpeg, .png)

### ฟีเจอร์เพิ่มเติม
- แสดงชื่อไฟล์และขนาดไฟล์หลังจากเลือก
- สามารถเปลี่ยนไฟล์ได้โดยคลิก "เปลี่ยนไฟล์"
- สามารถลบไฟล์ที่เลือกได้โดยคลิกปุ่ม X
- แสดงสถานะการอัพโหลดขณะบันทึก

---

## 2️⃣ ตรวจสอบสถานะเอกสาร

### คำอธิบาย
เมื่อคลิกที่ร้านค้าใดๆ ในตาราง Dashboard จะเปิด Dialog แสดงรายละเอียดร้าน ซึ่งจะมีส่วน **"สถานะเอกสาร"** แสดงข้อมูลการอัพโหลดเอกสารของร้านนั้น

### สถานะโดยรวม

#### ✅ อัพโหลดครบถ้วน (สีเขียว)
- อัพโหลดเอกสารครบทั้ง 3 ประเภท
- แสดงจำนวน "3/3"
- แสดงประเภทการส่ง (รายวัน/รายสัปดาห์)

#### ⚠️ อัพโหลดไม่ครบ (สีเหลือง)
- อัพโหลดเอกสารบางประเภท
- แสดงจำนวนที่อัพโหลดแล้ว เช่น "2/3" หรือ "1/3"
- แสดงประเภทการส่ง (รายวัน/รายสัปดาห์)

#### ❌ ยังไม่ได้อัพโหลด (สีแดง)
- ยังไม่มีเอกสารใดๆ
- แสดงข้อความ "ยังไม่ได้อัพโหลด"

### รายละเอียดเอกสารแต่ละประเภท

แสดงสถานะของเอกสารทั้ง 3 ประเภท:

#### 📈 รายรับ (สีเขียว)
- แสดงชื่อไฟล์ (ถ้ามี)
- สถานะ: ✓ อัพโหลดแล้ว หรือ ✗ ยังไม่อัพโหลด

#### 📉 รายจ่าย (สีแดง)
- แสดงชื่อไฟล์ (ถ้ามี)
- สถานะ: ✓ อัพโหลดแล้ว หรือ ✗ ยังไม่อัพโหลด

#### 💰 กำไร (สีน้ำเงิน)
- แสดงชื่อไฟล์ (ถ้ามี)
- สถานะ: ✓ อัพโหลดแล้ว หรือ ✗ ยังไม่อัพโหลด

### ตัวอย่างการแสดงผล

```
┌─────────────────────────────────────┐
│ 📄 สถานะเอกสาร                      │
├─────────────────────────────────────┤
│ ✅ อัพโหลดครบถ้วน          [3/3]   │
│ ประเภท: รายวัน                      │
│                                     │
│ รายละเอียดเอกสาร                    │
│                                     │
│ 📈 รายรับ                     ✓     │
│    revenue_shop001_15.pdf           │
│                                     │
│ 📉 รายจ่าย                    ✓     │
│    expense_shop001_15.pdf           │
│                                     │
│ 💰 กำไร                       ✓     │
│    profit_shop001_15.pdf            │
└─────────────────────────────────────┘
```

---

## 📁 ไฟล์ที่เกี่ยวข้อง

### หน้าและ Widgets
- `lib/pages/add_document_page.dart` - หน้าหลักสำหรับเพิ่มเอกสาร
- `lib/pages/dashboard_page_new.dart` - Dashboard ที่มีเมนูเข้าถึงฟีเจอร์
- `lib/pages/dashboard_page_new_helper.dart` - Helper functions สำหรับ popup menu
- `lib/widgets/shop_detail_dialog.dart` - Dialog แสดงรายละเอียดร้าน (อัพเดทเพื่อแสดงสถานะเอกสาร)
- `lib/widgets/document_status_widget.dart` - Widget แสดงสถานะเอกสาร

### Models และ Services
- `lib/models/document_status_model.dart` - Model สำหรับสถานะเอกสาร
- `lib/services/document_service.dart` - Service สำหรับดึงข้อมูลสถานะเอกสาร

---

## 🔧 การติดตั้ง

### Dependencies
ต้องเพิ่ม package `file_picker` ใน `pubspec.yaml`:
```yaml
dependencies:
  file_picker: ^8.1.4
```

### คำสั่งติดตั้ง
```bash
flutter pub get
```

---

## 🧪 การทดสอบ

### ข้อมูลจาก API
ระบบจะดึงสถานะเอกสารจาก API `/api/dashboard/shops` โดยอัตโนมัติ

### ตัวอย่างข้อมูลทดสอบ
เพิ่มฟิลด์เหล่านี้ในข้อมูลร้านค้าของคุณ:

```json
{
  "shop_id": "SHOP000001",
  "shop_name": "Coco Merchant",
  
  // กรณีที่ 1: อัพโหลดครบถ้วน
  "document_period": "daily",
  "has_revenue_doc": true,
  "has_expense_doc": true,
  "has_profit_doc": true,
  "revenue_file_name": "revenue_shop001_15.pdf",
  "expense_file_name": "expense_shop001_15.pdf",
  "profit_file_name": "profit_shop001_15.pdf",
  "document_upload_date": "2025-10-02T10:30:00Z"
}
```

```json
{
  "shop_id": "SHOP000002",
  "shop_name": "Green Tea Shop",
  
  // กรณีที่ 2: อัพโหลดไม่ครบ (2/3)
  "document_period": "weekly",
  "has_revenue_doc": true,
  "has_expense_doc": true,
  "has_profit_doc": false,
  "revenue_file_name": "revenue_shop002_week42.pdf",
  "expense_file_name": "expense_shop002_week42.pdf",
  "profit_file_name": null,
  "document_upload_date": "2025-10-01T14:20:00Z"
}
```

```json
{
  "shop_id": "SHOP000003",
  "shop_name": "Coffee Corner",
  
  // กรณีที่ 3: ยังไม่ได้อัพโหลด
  "document_period": null,
  "has_revenue_doc": null,
  "has_expense_doc": null,
  "has_profit_doc": null,
  "revenue_file_name": null,
  "expense_file_name": null,
  "profit_file_name": null,
  "document_upload_date": null
}
```

---

## 🚀 API Endpoints (สำหรับ Backend)

### ⚠️ สำคัญ: โครงสร้างข้อมูลที่ต้องมี

สถานะเอกสารจะถูกดึงมาจาก API `/api/dashboard/shops` โดยต้องเพิ่มฟิลด์เหล่านี้ในข้อมูลแต่ละร้าน:

```json
{
  "success": true,
  "data": {
    "shops": [
      {
        "shop_id": "SHOP000001",
        "shop_name": "Coco Merchant",
        "annual_deposit": 2077700,
        "annual_withdraw": 987084,
        
        // ฟิลด์สถานะเอกสาร (เพิ่มใหม่)
        "document_period": "daily",  // "daily" หรือ "weekly" หรือ null
        "has_revenue_doc": true,     // true/false/null
        "has_expense_doc": true,     // true/false/null
        "has_profit_doc": false,     // true/false/null
        "revenue_file_name": "revenue_shop001_15.pdf",  // หรือ null
        "expense_file_name": "expense_shop001_15.pdf",  // หรือ null
        "profit_file_name": null,    // หรือ null
        "document_upload_date": "2025-10-02T10:30:00Z", // ISO 8601 หรือ null
        
        // ข้อมูลรายวัน (เดิม)
        "deposit_1": 5000,
        "withdraw_1": 2000,
        ...
      }
    ]
  }
}
```

### 1. ดึงข้อมูลร้านพร้อมสถานะเอกสาร
```
GET /api/dashboard/shops?date=YYYY-MM-DD
```

**Response ต้องมีฟิลด์เหล่านี้:**
- `document_period`: ประเภทการส่ง ("daily" | "weekly" | null)
- `has_revenue_doc`: มีเอกสารรายรับหรือไม่ (boolean | null)
- `has_expense_doc`: มีเอกสารรายจ่ายหรือไม่ (boolean | null)
- `has_profit_doc`: มีเอกสารกำไรหรือไม่ (boolean | null)
- `revenue_file_name`: ชื่อไฟล์รายรับ (string | null)
- `expense_file_name`: ชื่อไฟล์รายจ่าย (string | null)
- `profit_file_name`: ชื่อไฟล์กำไร (string | null)
- `document_upload_date`: วันที่อัพโหลด (ISO 8601 string | null)

### 2. อัพโหลดเอกสาร
```
POST /api/documents/upload
```

**Request (multipart/form-data):**
- `shop_id`: string (required)
- `period`: "daily" | "weekly" (required)
- `date`: YYYY-MM-DD (required)
- `revenue_file`: file (optional)
- `expense_file`: file (optional)
- `profit_file`: file (optional)

**Response:**
```json
{
  "success": true,
  "message": "อัพโหลดเอกสารสำเร็จ",
  "data": {
    "shop_id": "SHOP000001",
    "period": "daily",
    "uploaded_files": ["revenue", "expense", "profit"],
    "document_upload_date": "2025-10-02T10:30:00Z"
  }
}
```

**หมายเหตุ:** หลังจากอัพโหลดสำเร็จ ต้องอัพเดทฟิลด์สถานะเอกสารในฐานข้อมูลร้านค้า

---

## ✅ TODO: การพัฒนาต่อ

### ระบบอัพโหลด
- [ ] เชื่อมต่อกับ API สำหรับอัพโหลดไฟล์จริง
- [ ] เพิ่มการตรวจสอบขนาดไฟล์สูงสุด (เช่น 10MB)
- [ ] เพิ่มการแสดง progress bar ขณะอัพโหลด
- [ ] เพิ่มการบีบอัดรูปภาพก่อนอัพโหลด
- [ ] เพิ่มการอัพโหลดหลายไฟล์พร้อมกัน

### ระบบตรวจสอบสถานะ
- [ ] เชื่อมต่อกับ API สำหรับดึงสถานะเอกสารจริง
- [ ] เพิ่มการ cache ข้อมูลสถานะเพื่อลดการเรียก API
- [ ] เพิ่มการ refresh สถานะอัตโนมัติ
- [ ] เพิ่มตัวกรองแสดงเฉพาะร้านที่ยังไม่อัพโหลด

### ฟีเจอร์เพิ่มเติม
- [ ] เพิ่มการบันทึกประวัติการอัพโหลด
- [ ] เพิ่มการแจ้งเตือนเมื่ออัพโหลดสำเร็จ/ล้มเหลว
- [ ] เพิ่มปุ่มดาวน์โหลดเอกสารที่อัพโหลดแล้ว
- [ ] เพิ่มการลบเอกสารที่อัพโหลดผิด
- [ ] เพิ่มการแก้ไข/เปลี่ยนเอกสารที่อัพโหลดแล้ว
- [ ] เพิ่มการส่งการแจ้งเตือนเมื่อใกล้ถึงกำหนดส่งเอกสาร
- [ ] เพิ่มรายงานสรุปสถานะการอัพโหลดของทุกร้าน
- [ ] เพิ่มการ export รายงานเป็น PDF/Excel

---

## 📝 หมายเหตุ

- ระบบปัจจุบันใช้ข้อมูล Mock สำหรับทดสอบ
- ต้องพัฒนา Backend API ตาม Endpoints ที่กำหนด
- ควรเพิ่มการตรวจสอบสิทธิ์การเข้าถึงเอกสาร
- ควรเก็บไฟล์บน Cloud Storage (เช่น AWS S3, Google Cloud Storage)
- ควรเพิ่มการเข้ารหัสไฟล์ที่มีความสำคัญ
