# 🔗 การเชื่อมต่อสถานะเอกสารกับระบบ

## 📋 สรุปการเปลี่ยนแปลง

ระบบสถานะเอกสารได้ถูกเชื่อมต่อกับข้อมูลจริงจาก API แล้ว โดยไม่ใช้ Mock Data อีกต่อไป

---

## ✅ สิ่งที่เปลี่ยนแปลง

### 1. Model: `Shop` (dashboard_models.dart)

เพิ่มฟิลด์สถานะเอกสารใน Shop model:

```dart
class Shop {
  // ... ฟิลด์เดิม
  
  // ฟิลด์ใหม่สำหรับสถานะเอกสาร
  final String? documentPeriod;        // 'daily' หรือ 'weekly'
  final bool? hasRevenueDoc;           // มีเอกสารรายรับหรือไม่
  final bool? hasExpenseDoc;           // มีเอกสารรายจ่ายหรือไม่
  final bool? hasProfitDoc;            // มีเอกสารกำไรหรือไม่
  final String? revenueFileName;       // ชื่อไฟล์รายรับ
  final String? expenseFileName;       // ชื่อไฟล์รายจ่าย
  final String? profitFileName;        // ชื่อไฟล์กำไร
  final DateTime? documentUploadDate;  // วันที่อัพโหลด
  
  // Helper methods
  bool get hasAnyDocument;    // มีเอกสารอย่างน้อย 1 ประเภท
  bool get hasAllDocuments;   // มีเอกสารครบทั้ง 3 ประเภท
  int get documentCount;      // จำนวนเอกสารที่มี (0-3)
}
```

### 2. Widget: `DocumentStatusWidget`

เปลี่ยนจาก:
```dart
// เดิม - ใช้ Mock Data
class DocumentStatusWidget extends StatefulWidget {
  final String shopId;
  final DateTime selectedDate;
  
  // ดึงข้อมูลจาก DocumentService.getMockDocumentStatus()
}
```

เป็น:
```dart
// ใหม่ - ใช้ข้อมูลจริงจาก Shop
class DocumentStatusWidget extends StatelessWidget {
  final Shop shop;
  final DateTime selectedDate;
  
  // ใช้ข้อมูลจาก shop.hasRevenueDoc, shop.hasExpenseDoc, etc.
}
```

### 3. Shop Detail Dialog

เปลี่ยนการส่งพารามิเตอร์:
```dart
// เดิม
DocumentStatusWidget(
  shopId: widget.shop.shopId,
  selectedDate: currentDate,
)

// ใหม่
DocumentStatusWidget(
  shop: widget.shop,
  selectedDate: currentDate,
)
```

---

## 🔌 การเชื่อมต่อกับ API

### ข้อมูลที่ต้องมีจาก API

API Endpoint: `GET /api/dashboard/shops?date=YYYY-MM-DD`

**Response ต้องมีฟิลด์เหล่านี้ในแต่ละร้าน:**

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
        
        // ฟิลด์สถานะเอกสาร (เพิ่มใหม่) ⭐
        "document_period": "daily",
        "has_revenue_doc": true,
        "has_expense_doc": true,
        "has_profit_doc": false,
        "revenue_file_name": "revenue_shop001_15.pdf",
        "expense_file_name": "expense_shop001_15.pdf",
        "profit_file_name": null,
        "document_upload_date": "2025-10-02T10:30:00Z",
        
        // ข้อมูลรายวัน (เดิม)
        "deposit_1": 5000,
        "withdraw_1": 2000,
        ...
      }
    ]
  }
}
```

### ฟิลด์ที่จำเป็น

| ฟิลด์ | ประเภท | คำอธิบาย | ตัวอย่าง |
|-------|--------|----------|----------|
| `document_period` | string \| null | ประเภทการส่ง | "daily", "weekly", null |
| `has_revenue_doc` | boolean \| null | มีเอกสารรายรับ | true, false, null |
| `has_expense_doc` | boolean \| null | มีเอกสารรายจ่าย | true, false, null |
| `has_profit_doc` | boolean \| null | มีเอกสารกำไร | true, false, null |
| `revenue_file_name` | string \| null | ชื่อไฟล์รายรับ | "revenue_001.pdf", null |
| `expense_file_name` | string \| null | ชื่อไฟล์รายจ่าย | "expense_001.pdf", null |
| `profit_file_name` | string \| null | ชื่อไฟล์กำไร | "profit_001.pdf", null |
| `document_upload_date` | string \| null | วันที่อัพโหลด (ISO 8601) | "2025-10-02T10:30:00Z", null |

---

## 📊 ตัวอย่างสถานะต่างๆ

### กรณีที่ 1: อัพโหลดครบถ้วน ✅

```json
{
  "shop_id": "SHOP000001",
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

**แสดงผล:**
- 🟢 สถานะ: "อัพโหลดครบถ้วน"
- 📊 จำนวน: 3/3
- 📅 ประเภท: รายวัน
- ✓ รายรับ: revenue_shop001_15.pdf
- ✓ รายจ่าย: expense_shop001_15.pdf
- ✓ กำไร: profit_shop001_15.pdf

---

### กรณีที่ 2: อัพโหลดไม่ครบ ⚠️

```json
{
  "shop_id": "SHOP000002",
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

**แสดงผล:**
- 🟡 สถานะ: "อัพโหลดไม่ครบ"
- 📊 จำนวน: 2/3
- 📅 ประเภท: รายสัปดาห์
- ✓ รายรับ: revenue_shop002_week42.pdf
- ✓ รายจ่าย: expense_shop002_week42.pdf
- ✗ กำไร: ยังไม่อัพโหลด

---

### กรณีที่ 3: ยังไม่ได้อัพโหลด ❌

```json
{
  "shop_id": "SHOP000003",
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

**แสดงผล:**
- 🔴 สถานะ: "ยังไม่ได้อัพโหลด"
- 📊 จำนวน: 0/3
- ไม่แสดงรายละเอียดเอกสาร

---

## 🔄 การทำงานของระบบ

### 1. โหลดข้อมูลร้าน
```
Dashboard → DashboardService.getAllShops()
→ API: GET /api/dashboard/shops
→ Parse JSON → Shop.fromJson() / Shop.fromNewApiJson()
→ สร้าง Shop objects พร้อมสถานะเอกสาร
```

### 2. แสดงสถานะเอกสาร
```
คลิกร้านในตาราง → ShopDetailDialog
→ แสดง DocumentStatusWidget
→ อ่านข้อมูลจาก shop.hasRevenueDoc, shop.hasExpenseDoc, etc.
→ แสดงสถานะตามข้อมูลจริง
```

### 3. อัพโหลดเอกสาร
```
เมนู → เพิ่มเอกสารใหม่ → AddDocumentPage
→ เลือกประเภท + อัพโหลดไฟล์
→ POST /api/documents/upload
→ Backend อัพเดทฟิลด์สถานะเอกสารในฐานข้อมูล
→ รีเฟรช Dashboard → แสดงสถานะใหม่
```

---

## 🛠️ การทดสอบ

### ขั้นตอนที่ 1: เตรียมข้อมูลทดสอบ

เพิ่มฟิลด์สถานะเอกสารในฐานข้อมูลของคุณ:

```sql
-- ตัวอย่าง SQL (ปรับตามฐานข้อมูลของคุณ)
ALTER TABLE shops ADD COLUMN document_period VARCHAR(10);
ALTER TABLE shops ADD COLUMN has_revenue_doc BOOLEAN;
ALTER TABLE shops ADD COLUMN has_expense_doc BOOLEAN;
ALTER TABLE shops ADD COLUMN has_profit_doc BOOLEAN;
ALTER TABLE shops ADD COLUMN revenue_file_name VARCHAR(255);
ALTER TABLE shops ADD COLUMN expense_file_name VARCHAR(255);
ALTER TABLE shops ADD COLUMN profit_file_name VARCHAR(255);
ALTER TABLE shops ADD COLUMN document_upload_date TIMESTAMP;
```

### ขั้นตอนที่ 2: เพิ่มข้อมูลทดสอบ

```sql
-- ร้านที่อัพโหลดครบ
UPDATE shops SET 
  document_period = 'daily',
  has_revenue_doc = true,
  has_expense_doc = true,
  has_profit_doc = true,
  revenue_file_name = 'revenue_shop001_15.pdf',
  expense_file_name = 'expense_shop001_15.pdf',
  profit_file_name = 'profit_shop001_15.pdf',
  document_upload_date = NOW()
WHERE shop_id = 'SHOP000001';

-- ร้านที่อัพโหลดไม่ครบ
UPDATE shops SET 
  document_period = 'weekly',
  has_revenue_doc = true,
  has_expense_doc = true,
  has_profit_doc = false,
  revenue_file_name = 'revenue_shop002_week42.pdf',
  expense_file_name = 'expense_shop002_week42.pdf',
  profit_file_name = NULL,
  document_upload_date = NOW()
WHERE shop_id = 'SHOP000002';
```

### ขั้นตอนที่ 3: ทดสอบ API

```bash
# ทดสอบดึงข้อมูลร้าน
curl http://localhost:3000/api/dashboard/shops

# ตรวจสอบว่ามีฟิลด์สถานะเอกสารหรือไม่
```

### ขั้นตอนที่ 4: ทดสอบใน Flutter

1. รันแอป: `flutter run`
2. เปิด Dashboard
3. คลิกที่ร้านค้าในตาราง
4. ตรวจสอบส่วน "สถานะเอกสาร" ใน Dialog
5. ควรเห็นสถานะตามข้อมูลจริงจากฐานข้อมูล

---

## ✅ Checklist สำหรับ Backend Developer

- [ ] เพิ่มฟิลด์สถานะเอกสารในฐานข้อมูล (8 ฟิลด์)
- [ ] อัพเดท API `/api/dashboard/shops` ให้ส่งฟิลด์เหล่านี้มาด้วย
- [ ] สร้าง API `/api/documents/upload` สำหรับอัพโหลดเอกสาร
- [ ] อัพเดทฟิลด์สถานะหลังอัพโหลดสำเร็จ
- [ ] ทดสอบ API ด้วย Postman/curl
- [ ] ตรวจสอบว่า Response มีโครงสร้างถูกต้อง

---

## 📝 หมายเหตุสำคัญ

1. **ฟิลด์ทั้งหมดเป็น Optional (nullable)**
   - ถ้าร้านยังไม่อัพโหลด ให้ส่ง `null` ทั้งหมด
   - Frontend จะจัดการแสดงผลเป็น "ยังไม่ได้อัพโหลด"

2. **วันที่ต้องเป็น ISO 8601**
   - ตัวอย่าง: `"2025-10-02T10:30:00Z"`
   - Flutter จะ parse เป็น DateTime อัตโนมัติ

3. **ชื่อไฟล์ควรมีความหมาย**
   - แนะนำ: `{type}_{shopId}_{date}.{ext}`
   - ตัวอย่าง: `revenue_shop001_20251002.pdf`

4. **ไม่ต้องใช้ DocumentService อีกต่อไป**
   - ข้อมูลสถานะมาจาก Shop model โดยตรง
   - ไม่มี Mock Data แล้ว

---

## 🎉 สรุป

ระบบสถานะเอกสารได้ถูกเชื่อมต่อกับข้อมูลจริงแล้ว โดย:

✅ ไม่ใช้ Mock Data อีกต่อไป  
✅ ดึงข้อมูลจาก API `/api/dashboard/shops` โดยตรง  
✅ แสดงสถานะตามข้อมูลจริงในฐานข้อมูล  
✅ รองรับการอัพเดทแบบ Real-time  
✅ พร้อมใช้งานทันทีเมื่อ Backend เพิ่มฟิลด์ที่จำเป็น  

**Backend เพียงแค่เพิ่ม 8 ฟิลด์ในข้อมูลร้าน ระบบก็จะทำงานได้ทันที!** 🚀
