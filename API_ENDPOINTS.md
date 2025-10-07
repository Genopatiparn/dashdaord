# 🔌 API Endpoints ทั้งหมด

## 📋 สรุป

**รวม 19 APIs** ที่พร้อมใช้งาน

| ประเภท | จำนวน | แหล่งข้อมูล |
|---|---:|---|
| Health Check | 1 | - |
| Purchase APIs | 4 | ClickHouse (ร้าน 000) |
| Sale APIs | 5 | ClickHouse (ร้าน 000) |
| Stock APIs | 3 | ClickHouse (ร้าน 000) |
| Payment APIs | 3 | ClickHouse (ร้าน 000) |
| Journal APIs | 3 | ClickHouse (ร้าน 000) |

---

## 🏥 Health Check

### ตรวจสอบสถานะ Server
```
GET /health
```

**Response:**
```json
{
  "status": "OK",
  "timestamp": "2025-10-04T12:00:00.000Z",
  "uptime": 3600
}
```

---

## 📦 Purchase APIs (เอกสารซื้อ)

### 1. ดึงข้อมูลเอกสารซื้อ
```
GET /api/purchases
```

**Query Parameters:**
- `branch_sync` (optional) - รหัสร้าน
- `status_cancel` (optional) - สถานะยกเลิก
- `doc_type` (optional) - ประเภทเอกสาร (CREDIT, CASH)
- `start_date` (optional) - วันที่เริ่มต้น (YYYY-MM-DD)
- `end_date` (optional) - วันที่สิ้นสุด (YYYY-MM-DD)
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Example:**
```bash
curl "http://localhost:3000/api/purchases?branch_sync=000&limit=10"
```

**Response:**
```json
{
  "success": true,
  "data": [...],
  "count": 10
}
```

---

### 2. ดึงรายละเอียดเอกสารซื้อ
```
GET /api/purchases/:branch_sync/:doc_no/details
```

**Example:**
```bash
curl "http://localhost:3000/api/purchases/000/PU6810-0022/details"
```

---

### 3. สรุปยอดซื้อ
```
GET /api/purchases/summary
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/purchases/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "total_documents": 5312,
    "total_amount": 195337094,
    "total_value": 182500000,
    "total_discount": 9125000,
    "total_vat_value": 12837094
  }
}
```

---

### 4. สรุปยอดซื้อตามซัพพลายเออร์
```
GET /api/purchases/by-supplier
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/purchases/by-supplier?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

---

## 🛒 Sale APIs (เอกสารขาย)

### 1. ดึงข้อมูลเอกสารขาย
```
GET /api/sales
```

**Query Parameters:**
- `branch_sync` (optional) - รหัสร้าน
- `status_cancel` (optional) - สถานะยกเลิก
- `doc_type` (optional) - ประเภทเอกสาร (CREDIT, CASH)
- `start_date` (optional) - วันที่เริ่มต้น (YYYY-MM-DD)
- `end_date` (optional) - วันที่สิ้นสุด (YYYY-MM-DD)
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Example:**
```bash
curl "http://localhost:3000/api/sales?branch_sync=000&limit=10"
```

---

### 2. ดึงรายละเอียดเอกสารขาย
```
GET /api/sales/:branch_sync/:doc_no/details
```

**Example:**
```bash
curl "http://localhost:3000/api/sales/000/CA680930-0002/details"
```

---

### 3. สรุปยอดขาย
```
GET /api/sales/summary
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/sales/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "total_documents": 1067,
    "total_amount": 166579655,
    "total_value": 155000000,
    "total_discount": 7750000,
    "total_vat_value": 11579655
  }
}
```

---

### 4. สรุปยอดขายตามลูกค้า
```
GET /api/sales/by-customer
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/sales/by-customer?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

---

### 5. สินค้าขายดี (Top Products)
```
GET /api/sales/top-products
```

**Query Parameters:**
- `branch_sync` (required) - รหัสร้าน
- `start_date` (required) - วันที่เริ่มต้น
- `end_date` (required) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนสินค้า (default: 10)

**Example:**
```bash
curl "http://localhost:3000/api/sales/top-products?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30&limit=20"
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM0123",
      "item_name": "สินค้า A",
      "total_qty": 1250,
      "total_amount": 5625000
    }
  ]
}
```

---

## 📊 Stock APIs (สต็อก)

### 1. ดึงข้อมูลเคลื่อนไหวสต็อก
```
GET /api/stock/movements
```

**Query Parameters:**
- `branch_sync` (optional) - รหัสร้าน
- `item_code` (optional) - รหัสสินค้า
- `wh_code` (optional) - รหัสคลัง
- `doc_type` (optional) - ประเภทเอกสาร
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Example:**
```bash
curl "http://localhost:3000/api/stock/movements?branch_sync=000&limit=50"
```

---

### 2. สรุปสต็อกคงเหลือ
```
GET /api/stock/balance
```

**Query Parameters:**
- `branch_sync` (required) - รหัสร้าน
- `wh_code` (optional) - รหัสคลัง

**Example:**
```bash
curl "http://localhost:3000/api/stock/balance?branch_sync=000"
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "item_code": "ITEM0123",
      "item_name": "สินค้า A",
      "wh_code": "WH01",
      "wh_name": "คลังหลัก",
      "balance_qty": 150,
      "balance_amount": 675000
    }
  ],
  "count": 100
}
```

---

### 3. ประวัติการเคลื่อนไหวของสินค้า
```
GET /api/stock/item-history
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `item_code` - รหัสสินค้า
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/stock/item-history?branch_sync=000&item_code=ITEM0123&start_date=2025-03-01&end_date=2025-09-30"
```

---

## 💰 Payment APIs (การชำระเงิน)

### 1. ดึงข้อมูลการชำระเงิน
```
GET /api/payments
```

**Query Parameters:**
- `branch_sync` (optional) - รหัสร้าน
- `status_cancel` (optional) - สถานะยกเลิก
- `pay_type` (optional) - ประเภทการรับ/จ่าย (in, out)
- `debtor_creditor_type` (optional) - ประเภท (CUSTOMER, SUPPLIER, OTHER)
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Example:**
```bash
curl "http://localhost:3000/api/payments?branch_sync=000&pay_type=in&limit=30"
```

---

### 2. สรุปการชำระเงิน
```
GET /api/payments/summary
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/payments/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "pay_type": "in",
      "total_documents": 1067,
      "total_amount": 166579655,
      "total_cash": 120000000,
      "total_transfer": 35000000,
      "total_card": 11579655
    }
  ]
}
```

---

### 3. สรุปวิธีการชำระเงิน
```
GET /api/payments/methods
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/payments/methods?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

**Response:**
```json
{
  "success": true,
  "data": {
    "cash_total": 120000000,
    "transfer_total": 35000000,
    "card_total": 11579655,
    "cheque_total": 0,
    "wallet_total": 0,
    "other_total": 0
  }
}
```

---

## 📚 Journal APIs (บัญชี)

### 1. ดึงข้อมูลรายการบัญชี
```
GET /api/journals
```

**Query Parameters:**
- `branch_sync` (optional) - รหัสร้าน
- `account_code` (optional) - รหัสบัญชี
- `book_code` (optional) - รหัสสมุดบัญชี
- `period_number` (optional) - งวดบัญชี
- `account_year` (optional) - ปีภาษี
- `start_date` (optional) - วันที่เริ่มต้น
- `end_date` (optional) - วันที่สิ้นสุด
- `limit` (optional) - จำนวนข้อมูล (default: 100)

**Example:**
```bash
curl "http://localhost:3000/api/journals?branch_sync=000&account_year=2025&limit=50"
```

---

### 2. สรุปยอดบัญชี
```
GET /api/journals/account-summary
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `start_date` - วันที่เริ่มต้น
- `end_date` - วันที่สิ้นสุด

**Example:**
```bash
curl "http://localhost:3000/api/journals/account-summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "account_code": "1101",
      "account_name": "เงินสด",
      "account_type": "สินทรัพย์",
      "total_debit": 166579655,
      "total_credit": 195337094,
      "balance": -28757439
    }
  ],
  "count": 50
}
```

---

### 3. งบทดลอง (Trial Balance)
```
GET /api/journals/trial-balance
```

**Query Parameters (Required):**
- `branch_sync` - รหัสร้าน
- `period_number` - งวดบัญชี
- `account_year` - ปีภาษี

**Example:**
```bash
curl "http://localhost:3000/api/journals/trial-balance?branch_sync=000&period_number=09&account_year=2025"
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "account_code": "1101",
      "account_name": "เงินสด",
      "account_type": "สินทรัพย์",
      "total_debit": 166579655,
      "total_credit": 195337094
    }
  ],
  "count": 100
}
```

---

## 📝 Response Format

### Success Response
```json
{
  "success": true,
  "data": [...],
  "count": 10
}
```

### Error Response
```json
{
  "success": false,
  "error": "Error message here"
}
```

---

## 🔒 Security & Rate Limiting

### Rate Limiting
- **100 requests/นาที** ต่อ IP
- Response: `429 Too Many Requests` เมื่อเกินขีด

### Security Headers
- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: DENY`
- `X-XSS-Protection: 1; mode=block`

### Cache
- GET requests ถูก cache 5 นาที
- Header: `X-Cache: HIT` หรือ `X-Cache: MISS`

---

## 🎯 ตัวอย่างการใช้งาน

### JavaScript (Fetch)
```javascript
// ดึงข้อมูลเอกสารขาย
const response = await fetch('http://localhost:3000/api/sales?branch_sync=000&limit=10');
const data = await response.json();
console.log(data);
```

### cURL
```bash
# ดูสรุปยอดขาย
curl "http://localhost:3000/api/sales/summary?branch_sync=000&start_date=2025-03-01&end_date=2025-09-30"
```

### Postman
```
GET http://localhost:3000/api/sales/top-products
Params:
  - branch_sync: 000
  - start_date: 2025-03-01
  - end_date: 2025-09-30
  - limit: 20
```

---

## 📊 สรุป

- **19 APIs** พร้อมใช้งาน
- **แหล่งข้อมูล**: ClickHouse Database (ร้าน 000)
- **ข้อมูล**: 102,390+ รายการ
- **ช่วงเวลา**: มีนาคม - ตุลาคม 2025
- **Server**: http://localhost:3000

---

**API Documentation อัพเดทล่าสุด: 4 ตุลาคม 2025** ✅
