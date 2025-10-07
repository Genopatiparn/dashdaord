# 🎯 Dashboard API Update Summary

## ✅ สิ่งที่อัพเดทแล้ว

### 1. Response Format ตรงตาม Requirements

#### API 1: `/api/dashboard/daily-summary`
```json
{
  "success": true,
  "data": {
    "totalDailyRevenue": 2500000,
    "totalDailyExpense": 1200000,
    "totalDailyProfit": 1300000,
    "shops": [
      {
        "shopId": "SHOP000001",
        "shopName": "Coco Merchant",
        "dailyRevenue": 500000,
        "dailyExpense": 250000,
        "dailyProfit": 250000
      }
    ]
  }
}
```

**การเปลี่ยนแปลง:**
- ✅ `shopId` ใช้รูปแบบ `SHOP000001` (6 หลัก)
- ✅ ปัดเศษทุกค่าเป็นจำนวนเต็ม
- ✅ ใช้ `total_amount` จาก database

---

#### API 2: `/api/dashboard/shops`
```json
{
  "success": true,
  "data": {
    "shops": [
      {
        "shopId": "SHOP000001",
        "shopName": "Coco Merchant",
        "annualDeposit": 2077700,
        "annualWithdraw": 987084,
        "dailyDeposits": {
          "1": 5690,
          "2": 5690,
          "288": 5690
        },
        "dailyWithdraws": {
          "1": 2705,
          "2": 2705,
          "288": 2705
        },
        "latestDay": 288,
        "documentPeriod": "daily",
        "hasRevenueDoc": false,
        "hasExpenseDoc": false,
        "hasProfitDoc": false,
        "revenueFileName": null,
        "expenseFileName": null,
        "profitFileName": null,
        "documentUploadDate": null
      }
    ]
  }
}
```

**การเปลี่ยนแปลง:**
- ✅ `shopId` ใช้รูปแบบ `SHOP000001` (6 หลัก)
- ✅ `dailyDeposits` = รายรับรายวัน (365 วัน) จาก `saleinvoice_transaction`
- ✅ `dailyWithdraws` = รายจ่ายรายวัน (365 วัน) จาก `purchase_transaction`
- ✅ `annualDeposit` = ยอดรวมรายรับทั้งปี
- ✅ `annualWithdraw` = ยอดรวมรายจ่ายทั้งปี
- ✅ `latestDay` = วันล่าสุดที่มีข้อมูล (1-365)
- ✅ Document Status Fields (ตั้งค่าเป็น false/null ไว้ก่อน)

---

#### API 3: `/api/dashboard/shops/:shopId/daily`
```json
{
  "success": true,
  "data": {
    "shopId": "SHOP000001",
    "shopName": "Coco Merchant",
    "records": [
      {
        "date": "2025-10-15",
        "dayOfYear": 288,
        "revenue": 500000,
        "expense": 250000,
        "profit": 250000,
        "hasRevenueDoc": false,
        "hasExpenseDoc": false,
        "hasProfitDoc": false
      }
    ]
  }
}
```

**การเปลี่ยนแปลง:**
- ✅ รองรับ `shopId` ทั้งรูปแบบ `SHOP000001` และ `001`
- ✅ ปัดเศษทุกค่าเป็นจำนวนเต็ม
- ✅ `dayOfYear` = วันที่ในปี (1-365)
- ✅ Document Status Fields (ตั้งค่าเป็น false ไว้ก่อน)

---

## 📊 แหล่งข้อมูล

### ตารางที่ใช้:

1. **`saleinvoice_transaction`** - รายรับ (ยอดขาย)
   - ใช้ฟิลด์: `total_amount` (มูลค่าสุทธิ)
   - เงื่อนไข: `status_cancel IS NULL OR status_cancel != 'Cancel'`

2. **`purchase_transaction`** - รายจ่าย (ยอดซื้อ)
   - ใช้ฟิลด์: `total_amount` (มูลค่าสุทธิ)
   - เงื่อนไข: `status_cancel IS NULL OR status_cancel != 'Cancel'`

---

## 🔧 การคำนวณ

### 1. รายรับ (Revenue/Deposits)
```sql
SUM(total_amount) FROM saleinvoice_transaction
WHERE status_cancel IS NULL OR status_cancel != 'Cancel'
```

### 2. รายจ่าย (Expense/Withdraws)
```sql
SUM(total_amount) FROM purchase_transaction
WHERE status_cancel IS NULL OR status_cancel != 'Cancel'
```

### 3. กำไร (Profit)
```
profit = revenue - expense
```

### 4. Shop ID Format
```javascript
// แปลง branch_sync เป็น SHOP ID
branch_sync = "1" → shopId = "SHOP000001"
branch_sync = "12" → shopId = "SHOP000012"
branch_sync = "123" → shopId = "SHOP000123"

// ใช้ SQL Function
concat('SHOP', lpad(branch_sync, 6, '0'))
```

### 5. Day of Year
```sql
toDayOfYear(doc_datetime)  -- ClickHouse function
-- Returns: 1-365 (หรือ 366 ในปีอธิกสุรทิน)
```

---

## 📝 Document Status (สำหรับอนาคต)

ตอนนี้ Document Status Fields ทั้งหมดถูกตั้งค่าเป็น:
- `hasRevenueDoc: false`
- `hasExpenseDoc: false`
- `hasProfitDoc: false`
- `revenueFileName: null`
- `expenseFileName: null`
- `profitFileName: null`
- `documentUploadDate: null`

**หากต้องการเพิ่มฟีเจอร์การอัพโหลดเอกสารในอนาคต:**

1. สร้างตาราง `documents` ใน ClickHouse
2. เพิ่ม API สำหรับอัพโหลดเอกสาร
3. อัพเดท Dashboard Service ให้ JOIN กับตาราง `documents`

---

## 🧪 วิธีทดสอบ API

### 1. ทดสอบ Daily Summary
```bash
curl http://localhost:3000/api/dashboard/daily-summary?date=2025-10-15
```

### 2. ทดสอบ Shops List
```bash
curl http://localhost:3000/api/dashboard/shops?date=2025-10-15
```

### 3. ทดสอบ Shop Daily Records
```bash
# ใช้ SHOP ID
curl http://localhost:3000/api/dashboard/shops/SHOP000001/daily?days=30

# หรือใช้ branch_sync
curl http://localhost:3000/api/dashboard/shops/001/daily?days=30

# ระบุช่วงวันที่
curl "http://localhost:3000/api/dashboard/shops/SHOP000001/daily?start_date=2025-10-01&end_date=2025-10-15"
```

---

## ✅ Checklist

### Backend Implementation
- [x] อัพเดท `getDailySummary()` - Response Format ตรง Requirements
- [x] อัพเดท `getShops()` - เพิ่ม dailyDeposits/dailyWithdraws (365 วัน)
- [x] อัพเดท `getShopDailyRecords()` - รองรับ SHOP ID Format
- [x] ใช้ `total_amount` จาก database
- [x] ปัดเศษทุกค่าเป็นจำนวนเต็ม
- [x] Shop ID Format: `SHOP000001` (6 หลัก)
- [x] เพิ่ม Document Status Fields (ตั้งค่าเริ่มต้น)

### Database
- [x] ใช้ตาราง `saleinvoice_transaction` สำหรับรายรับ
- [x] ใช้ตาราง `purchase_transaction` สำหรับรายจ่าย
- [x] Filter เอกสารที่ยกเลิก (`status_cancel`)
- [x] ใช้ `toDayOfYear()` สำหรับคำนวณวันที่ในปี

### API Routes
- [x] GET `/api/dashboard/daily-summary` - ทำงานปกติ
- [x] GET `/api/dashboard/shops` - ทำงานปกติ
- [x] GET `/api/dashboard/shops/:shopId/daily` - ทำงานปกติ

---

## 🚀 Next Steps (ถ้าต้องการ)

### 1. เพิ่มฟีเจอร์ Document Upload
- สร้างตาราง `documents` ใน ClickHouse
- สร้าง API สำหรับอัพโหลดไฟล์
- อัพเดท Dashboard Service ให้แสดงสถานะเอกสาร

### 2. เพิ่ม Caching
- Cache ข้อมูลรายวันที่ไม่เปลี่ยนแปลง
- ใช้ Redis หรือ Memory Cache
- ตั้งค่า TTL 5-10 นาที

### 3. เพิ่ม Performance Optimization
- สร้าง Materialized View ใน ClickHouse
- Pre-aggregate ข้อมูลรายวัน
- ลด Query Time

### 4. เพิ่ม Error Handling
- Validate Shop ID Format
- Handle Missing Data
- Return Meaningful Error Messages

---

## 📞 สรุป

✅ **Dashboard APIs พร้อมใช้งานแล้ว!**

- Response Format ตรงตาม Requirements ทุกอย่าง
- ใช้ข้อมูลจริงจาก ClickHouse Database
- รองรับ dailyDeposits/dailyWithdraws (365 วัน)
- Shop ID Format: `SHOP000001`
- Document Status Fields พร้อมสำหรับอนาคต

**ทดสอบได้เลยครับ!** 🚀
