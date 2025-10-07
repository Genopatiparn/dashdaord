# 📚 เอกสาร API ทั้งหมดในระบบ

## 🌐 Base URL
```
http://localhost:3000/api
```

---

## 📊 1. DASHBOARD APIs (แดชบอร์ด)

### 1.1 สรุปรายวันทุกร้าน
**GET** `/api/dashboard/daily-summary`

**Query Parameters:**
- `date` (optional) - วันที่ต้องการดูข้อมูล (YYYY-MM-DD) ถ้าไม่ระบุจะใช้วันปัจจุบัน

**Response:**
```json
{
  "success": true,
  "data": {
    "date": "2024-01-15",
    "total_shops": 14,
    "total_revenue": 1250000.00,
    "total_expense": 850000.00,
    "total_profit": 400000.00,
    "shops": [...]
  }
}
```

### 1.2 รายการร้านทั้งหมด
**GET** `/api/dashboard/shops`

**Query Parameters:**
- `date` (optional) - วันที่ต้องการดูข้อมูล (YYYY-MM-DD)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "shop_id": "001",
      "shop_name": "ร้านค้าสาขา 1",
      "revenue": 85000.00,
      "expense": 62000.00,
      "profit": 23000.00
    }
  ]
}
```

### 1.3 ข้อมูลรายวันของร้าน
**GET** `/api/dashboard/shops/:shopId/daily`

**Path Parameters:**
- `shopId` - รหัสร้าน (เช่น "001", "002")

**Query Parameters:**
- `start_date` (optional) - วันที่เริ่มต้น (YYYY-MM-DD)
- `end_date` (optional) - วันที่สิ้นสุด (YYYY-MM-DD)
- `days` (optional) - จำนวนวันย้อนหลัง (default: 30)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "date": "2024-01-15",
      "revenue": 85000.00,
      "expense": 62000.00,
      "profit": 23000.00,
      "daily_deposits": [
        {"date": "2024-01-15", "amount": 50000.00},
        {"date": "2024-01-14", "amount": 45000.00}
      ],
      "daily_withdraws": [
        {"date": "2024-01-15", "amount": 30000.00}
      ],
      "document_status": {
        "pending": 5,
        "approved": 120,
        "cancelled": 2
      }
    }
  ]
}
```

### 1.4 สรุปภาพรวมทั้งหมด
**GET** `/api/dashboard/summary`

**Response:**
```json
{
  "success": true,
  "data": {
    "total_shops": 14,
    "total_revenue": 15000000.00,
    "total_expense": 10500000.00,
    "total_profit": 4500000.00,
    "period": "2024-01"
  }
}
```

---

## 📈 2. REPORT APIs (รายงาน)

### 2.1 รายงานรายวัน
**GET** `/api/reports/daily`

**Query Parameters:**
- `shop_id` (optional) - รหัสร้าน (ถ้าไม่ระบุจะแสดงทุกร้าน)
- `start_date` (required) - วันที่เริ่มต้น (YYYY-MM-DD)
- `end_date` (required) - วันที่สิ้นสุด (YYYY-MM-DD)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "date": "2024-01-15",
      "shop_id": "001",
      "revenue": 85000.00,
      "expense": 62000.00,
      "profit": 23000.00,
      "sales_count": 45,
      "purchase_count": 12
    }
  ]
}
```

### 2.2 รายงานรายเดือน
**GET** `/api/reports/monthly`

**Query Parameters:**
- `shop_id` (optional) - รหัสร้าน
- `year` (optional) - ปี (default: ปีปัจจุบัน)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "month": "2024-01",
      "shop_id": "001",
      "revenue": 2550000.00,
      "expense": 1860000.00,
      "profit": 690000.00
    }
  ]
}
```

### 2.3 รายงานรายปี
**GET** `/api/reports/yearly`

**Query Parameters:**
- `shop_id` (optional) - รหัสร้าน
- `start_year` (optional) - ปีเริ่มต้น
- `end_year` (optional) - ปีสิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "year": 2024,
      "shop_id": "001",
      "revenue": 30600000.00,
      "expense": 22320000.00,
      "profit": 8280000.00
    }
  ]
}
```

### 2.4 สรุปทุกช่วงเวลา
**GET** `/api/reports/summary`

**Query Parameters:**
- `shop_id` (optional) - รหัสร้าน
- `date` (optional) - วันที่อ้างอิง (YYYY-MM-DD)

**Response:**
```json
{
  "success": true,
  "data": {
    "daily": {...},
    "monthly": {...},
    "yearly": {...}
  }
}
```

---

## 🛒 3. PURCHASE APIs (การซื้อ)

### 3.1 ดึงข้อมูลเอกสารซื้อ
**GET** `/api/purchases`

**Query Parameters:**
- `branch_sync` (optional) - รหัสสาขา
- `status_cancel` (optional) - สถานะยกเลิก (0=ปกติ, 1=ยกเลิก)
- `doc_type` (optional) - ประเภทเอกสาร
- `start_date` (optional) - วันที่เริ่มต้น (YYYY-MM-DD)
- `end_date` (optional) - วันที่สิ้นสุด (YYYY-MM-DD)
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "branch_sync": "001",
      "doc_no": "PO2401001",
      "doc_date": "2024-01-15",
      "doc_type": "PO",
      "supplier_code": "SUP001",
      "total_amount": 50000.00,
      "status_cancel": 0
    }
  ],
  "count": 45
}
```

### 3.2 รายละเอียดเอกสารซื้อ
**GET** `/api/purchases/:branch_sync/:doc_no/details`

**Path Parameters:**
- `branch_sync` - รหัสสาขา
- `doc_no` - เลขที่เอกสาร

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM001",
      "item_name": "สินค้า A",
      "qty": 10,
      "unit_price": 500.00,
      "amount": 5000.00
    }
  ],
  "count": 5
}
```

### 3.3 สรุปยอดซื้อ
**GET** `/api/purchases/summary`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": {
    "total_documents": 45,
    "total_amount": 2250000.00,
    "total_cancelled": 2,
    "cancelled_amount": 15000.00
  }
}
```

### 3.4 สรุปยอดซื้อตามซัพพลายเออร์
**GET** `/api/purchases/by-supplier`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "supplier_code": "SUP001",
      "supplier_name": "บริษัท ABC",
      "total_amount": 850000.00,
      "document_count": 15
    }
  ]
}
```

---

## 💰 4. SALE APIs (การขาย)

### 4.1 ดึงข้อมูลเอกสารขาย
**GET** `/api/sales`

**Query Parameters:**
- `branch_sync` (optional) - รหัสสาขา
- `status_cancel` (optional) - สถานะยกเลิก
- `doc_type` (optional) - ประเภทเอกสาร
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "branch_sync": "001",
      "doc_no": "SO2401001",
      "doc_date": "2024-01-15",
      "doc_type": "SO",
      "customer_code": "CUS001",
      "total_amount": 85000.00,
      "status_cancel": 0
    }
  ],
  "count": 120
}
```

### 4.2 รายละเอียดเอกสารขาย
**GET** `/api/sales/:branch_sync/:doc_no/details`

**Path Parameters:**
- `branch_sync` - รหัสสาขา
- `doc_no` - เลขที่เอกสาร

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM001",
      "item_name": "สินค้า A",
      "qty": 5,
      "unit_price": 800.00,
      "amount": 4000.00
    }
  ],
  "count": 8
}
```

### 4.3 สรุปยอดขาย
**GET** `/api/sales/summary`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": {
    "total_documents": 120,
    "total_amount": 3825000.00,
    "total_cancelled": 3,
    "cancelled_amount": 25000.00
  }
}
```

### 4.4 สรุปยอดขายตามลูกค้า
**GET** `/api/sales/by-customer`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "customer_code": "CUS001",
      "customer_name": "บริษัท XYZ",
      "total_amount": 1250000.00,
      "document_count": 25
    }
  ]
}
```

### 4.5 สินค้าขายดี
**GET** `/api/sales/top-products`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนสินค้า (default: 10)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM001",
      "item_name": "สินค้า A",
      "total_qty": 150,
      "total_amount": 120000.00,
      "sales_count": 45
    }
  ]
}
```

---

## 📦 5. STOCK APIs (สต็อก)

### 5.1 ข้อมูลเคลื่อนไหวสต็อก
**GET** `/api/stock/movements`

**Query Parameters:**
- `branch_sync` (optional) - รหัสสาขา
- `item_code` (optional) - รหัสสินค้า
- `wh_code` (optional) - รหัสคลังสินค้า
- `doc_type` (optional) - ประเภทเอกสาร
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "branch_sync": "001",
      "doc_no": "ST2401001",
      "doc_date": "2024-01-15",
      "item_code": "ITEM001",
      "wh_code": "WH01",
      "qty_in": 50,
      "qty_out": 0,
      "balance": 150
    }
  ],
  "count": 85
}
```

### 5.2 สรุปสต็อกคงเหลือ
**GET** `/api/stock/balance`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `wh_code` (optional) - รหัสคลังสินค้า

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM001",
      "item_name": "สินค้า A",
      "wh_code": "WH01",
      "balance": 150,
      "unit": "ชิ้น"
    }
  ],
  "count": 250
}
```

### 5.3 ประวัติการเคลื่อนไหวของสินค้า
**GET** `/api/stock/item-history`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `item_code` (required) - รหัสสินค้า
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "doc_date": "2024-01-15",
      "doc_no": "ST2401001",
      "doc_type": "รับเข้า",
      "qty_in": 50,
      "qty_out": 0,
      "balance": 150
    }
  ],
  "count": 35
}
```

---

## 💳 6. PAYMENT APIs (การชำระเงิน)

### 6.1 ข้อมูลการชำระเงิน
**GET** `/api/payments`

**Query Parameters:**
- `branch_sync` (optional) - รหัสสาขา
- `status_cancel` (optional) - สถานะยกเลิก
- `pay_type` (optional) - ประเภทการชำระ (PAY=จ่าย, REC=รับ)
- `debtor_creditor_type` (optional) - ประเภทลูกหนี้/เจ้าหนี้
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "branch_sync": "001",
      "doc_no": "PAY2401001",
      "doc_date": "2024-01-15",
      "pay_type": "PAY",
      "amount": 50000.00,
      "payment_method": "เงินสด"
    }
  ],
  "count": 65
}
```

### 6.2 สรุปการชำระเงิน
**GET** `/api/payments/summary`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": {
    "total_payment": 1250000.00,
    "total_receipt": 1850000.00,
    "net_amount": 600000.00,
    "document_count": 65
  }
}
```

### 6.3 สรุปวิธีการชำระเงิน
**GET** `/api/payments/methods`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "payment_method": "เงินสด",
      "total_amount": 850000.00,
      "count": 35
    },
    {
      "payment_method": "โอนเงิน",
      "total_amount": 1000000.00,
      "count": 25
    }
  ]
}
```

---

## 📒 7. JOURNAL APIs (บัญชี)

### 7.1 ข้อมูลรายการบัญชี
**GET** `/api/journals`

**Query Parameters:**
- `branch_sync` (optional) - รหัสสาขา
- `account_code` (optional) - รหัสบัญชี
- `book_code` (optional) - รหัสสมุดบัญชี
- `period_number` (optional) - งวดบัญชี
- `account_year` (optional) - ปีบัญชี
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "branch_sync": "001",
      "doc_no": "JV2401001",
      "doc_date": "2024-01-15",
      "account_code": "1101",
      "debit": 50000.00,
      "credit": 0.00,
      "description": "รับเงินสด"
    }
  ],
  "count": 150
}
```

### 7.2 สรุปยอดบัญชี
**GET** `/api/journals/account-summary`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "account_code": "1101",
      "account_name": "เงินสด",
      "total_debit": 2500000.00,
      "total_credit": 1800000.00,
      "balance": 700000.00
    }
  ],
  "count": 45
}
```

### 7.3 งบทดลอง
**GET** `/api/journals/trial-balance`

**Query Parameters:**
- `branch_sync` (required) - รหัสสาขา
- `period_number` (required) - งวดบัญชี (1-12)
- `account_year` (required) - ปีบัญชี (เช่น 2024)

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "account_code": "1101",
      "account_name": "เงินสด",
      "debit": 2500000.00,
      "credit": 1800000.00,
      "balance": 700000.00
    }
  ],
  "count": 45
}
```

---

## 🧪 8. TEST API

### 8.1 ทดสอบการทำงาน
**GET** `/api/test`

**Response:**
```json
{
  "success": true,
  "message": "API is working!",
  "timestamp": "2024-01-15T10:30:00.000Z"
}
```

---

## 📝 หมายเหตุ

### รูปแบบวันที่
- ใช้รูปแบบ `YYYY-MM-DD` เช่น `2024-01-15`

### Status Code
- `200` - สำเร็จ
- `400` - ข้อมูลไม่ถูกต้อง
- `500` - เกิดข้อผิดพลาดในเซิร์ฟเวอร์

### Middleware
- **Rate Limiting**: จำกัด 100 requests ต่อ 15 นาที
- **Caching**: แคชข้อมูล 5 นาที
- **Security**: CORS, Helmet, XSS Protection
- **Validation**: ตรวจสอบข้อมูลอินพุต

### ตัวอย่างการเรียกใช้

```javascript
// ดึงข้อมูลแดชบอร์ดรายวัน
fetch('http://localhost:3000/api/dashboard/daily-summary?date=2024-01-15')
  .then(res => res.json())
  .then(data => console.log(data));

// ดึงรายงานรายเดือน
fetch('http://localhost:3000/api/reports/monthly?shop_id=001&year=2024')
  .then(res => res.json())
  .then(data => console.log(data));

// ดึงข้อมูลการขาย
fetch('http://localhost:3000/api/sales?branch_sync=001&start_date=2024-01-01&end_date=2024-01-31')
  .then(res => res.json())
  .then(data => console.log(data));
```

---

## 📊 สรุป API ทั้งหมด

| กลุ่ม | จำนวน API | หมายเหตุ |
|-------|-----------|----------|
| Dashboard | 4 | แดชบอร์ดและสรุปภาพรวม |
| Reports | 4 | รายงานรายวัน/เดือน/ปี |
| Purchases | 4 | การซื้อและซัพพลายเออร์ |
| Sales | 5 | การขายและลูกค้า |
| Stock | 3 | สต็อกและคลังสินค้า |
| Payments | 3 | การชำระเงิน |
| Journals | 3 | บัญชีและงบทดลอง |
| Test | 1 | ทดสอบระบบ |
| **รวม** | **27 APIs** | |

---

**อัพเดทล่าสุด:** 6 ตุลาคม 2025
