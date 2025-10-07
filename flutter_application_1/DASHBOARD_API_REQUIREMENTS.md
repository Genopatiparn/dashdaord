# 🎯 Dashboard API Requirements

## ⚠️ ปัญหาปัจจุบัน

**Error:** `Failed to load shops: Status 404`

**สาเหตุ:** API endpoints สำหรับ Dashboard ยังไม่ได้ถูกสร้างใน Backend Server

---

## 📋 API ที่ต้องสร้าง (3 Endpoints)

### 1. Dashboard Daily Summary
```
GET /api/dashboard/daily-summary
```

**Query Parameters:**
- `date` (optional) - วันที่ (YYYY-MM-DD)

**Response Format:**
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

**ใช้สำหรับ:**
- แสดงสรุปยอดรวมทั้งหมดในวันที่เลือก
- แสดงข้อมูลรายร้านพร้อมยอดรายวัน

---

### 2. Dashboard Shops List
```
GET /api/dashboard/shops
```

**Query Parameters:**
- `date` (optional) - วันที่ (YYYY-MM-DD)

**Response Format:**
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
        "hasRevenueDoc": true,
        "hasExpenseDoc": true,
        "hasProfitDoc": true,
        "revenueFileName": "revenue_shop001_15.pdf",
        "expenseFileName": "expense_shop001_15.xlsx",
        "profitFileName": "profit_shop001_15.pdf",
        "documentUploadDate": "2025-10-14T10:30:00Z"
      }
    ]
  }
}
```

**ใช้สำหรับ:**
- แสดงรายการร้านค้าทั้งหมด
- แสดงข้อมูลรายรับ-รายจ่ายรายวัน (365 วัน)
- แสดงสถานะการอัพโหลดเอกสาร

---

### 3. Shop Daily Records
```
GET /api/dashboard/shops/:shopId/daily
```

**Query Parameters:**
- `startDate` (optional) - วันที่เริ่มต้น (YYYY-MM-DD)
- `endDate` (optional) - วันที่สิ้นสุด (YYYY-MM-DD)
- `days` (optional) - จำนวนวันย้อนหลัง

**Response Format:**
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
        "hasRevenueDoc": true,
        "hasExpenseDoc": true,
        "hasProfitDoc": true
      }
    ]
  }
}
```

**ใช้สำหรับ:**
- แสดงรายละเอียดร้านเฉพาะ (Shop Detail Dialog)
- แสดงกราฟรายรับ-รายจ่ายรายวัน

---

## 🗄️ แหล่งข้อมูล

### ตารางที่ต้องใช้:

1. **saleinvoice_transaction** - รายรับ (ยอดขาย)
   ```sql
   SELECT 
     branch_sync as shopId,
     SUM(total_net_amount) as dailyRevenue,
     DATE(doc_datetime) as date
   FROM saleinvoice_transaction
   WHERE status_cancel = 0
   GROUP BY branch_sync, DATE(doc_datetime)
   ```

2. **purchase_transaction** - รายจ่าย (ยอดซื้อ)
   ```sql
   SELECT 
     branch_sync as shopId,
     SUM(total_net_amount) as dailyExpense,
     DATE(doc_datetime) as date
   FROM purchase_transaction
   WHERE status_cancel = 0
   GROUP BY branch_sync, DATE(doc_datetime)
   ```

3. **ตารางร้านค้า** (ถ้ามี) - ข้อมูลร้าน
   ```sql
   SELECT 
     shop_id,
     shop_name,
     branch_code
   FROM shops
   ```

4. **ตารางเอกสาร** (ถ้ามี) - สถานะการอัพโหลด
   ```sql
   SELECT 
     shop_id,
     document_type,
     file_name,
     upload_date,
     period_type
   FROM documents
   WHERE shop_id = ?
   ORDER BY upload_date DESC
   ```

---

## 🔧 การคำนวณ

### 1. กำไรรายวัน (Daily Profit)
```
dailyProfit = dailyRevenue - dailyExpense
```

### 2. สถานะร้าน (Shop Status)
```javascript
if (dailyProfit >= 1800000) {
  status = "ON TARGET";        // สีแดง
} else if (dailyProfit >= 1500000) {
  status = "BELOW TARGET";     // สีเหลือง
} else {
  status = "POOR/ABNORMAL";    // สีเขียว
}
```

### 3. การนับร้านตามสถานะ
```javascript
onTargetCount = shops.filter(s => s.dailyProfit >= 1800000).length;
belowTargetCount = shops.filter(s => s.dailyProfit >= 1500000 && s.dailyProfit < 1800000).length;
poorAbnormalCount = shops.filter(s => s.dailyProfit < 1500000).length;
```

---

## 📊 ตัวอย่าง Implementation (Node.js + Express)

### 1. Daily Summary Endpoint

```javascript
// GET /api/dashboard/daily-summary
router.get('/daily-summary', async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = date ? new Date(date) : new Date();
    
    // Query รายรับรายวัน
    const revenueQuery = `
      SELECT 
        branch_sync as shopId,
        SUM(total_net_amount) as dailyRevenue
      FROM saleinvoice_transaction
      WHERE DATE(doc_datetime) = ?
        AND status_cancel = 0
      GROUP BY branch_sync
    `;
    
    // Query รายจ่ายรายวัน
    const expenseQuery = `
      SELECT 
        branch_sync as shopId,
        SUM(total_net_amount) as dailyExpense
      FROM purchase_transaction
      WHERE DATE(doc_datetime) = ?
        AND status_cancel = 0
      GROUP BY branch_sync
    `;
    
    const revenues = await db.query(revenueQuery, [targetDate]);
    const expenses = await db.query(expenseQuery, [targetDate]);
    
    // รวมข้อมูล
    const shops = revenues.map(rev => {
      const exp = expenses.find(e => e.shopId === rev.shopId) || { dailyExpense: 0 };
      return {
        shopId: rev.shopId,
        shopName: `Shop ${rev.shopId}`, // ดึงจากตารางร้าน
        dailyRevenue: rev.dailyRevenue,
        dailyExpense: exp.dailyExpense,
        dailyProfit: rev.dailyRevenue - exp.dailyExpense
      };
    });
    
    // คำนวณยอดรวม
    const totalDailyRevenue = shops.reduce((sum, s) => sum + s.dailyRevenue, 0);
    const totalDailyExpense = shops.reduce((sum, s) => sum + s.dailyExpense, 0);
    const totalDailyProfit = totalDailyRevenue - totalDailyExpense;
    
    res.json({
      success: true,
      data: {
        totalDailyRevenue,
        totalDailyExpense,
        totalDailyProfit,
        shops
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});
```

### 2. Shops List Endpoint

```javascript
// GET /api/dashboard/shops
router.get('/shops', async (req, res) => {
  try {
    const { date } = req.query;
    const targetDate = date ? new Date(date) : new Date();
    const year = targetDate.getFullYear();
    
    // Query รายรับทั้งปี (365 วัน)
    const revenueQuery = `
      SELECT 
        branch_sync as shopId,
        DAYOFYEAR(doc_datetime) as dayOfYear,
        SUM(total_net_amount) as amount
      FROM saleinvoice_transaction
      WHERE YEAR(doc_datetime) = ?
        AND status_cancel = 0
      GROUP BY branch_sync, DAYOFYEAR(doc_datetime)
    `;
    
    // Query รายจ่ายทั้งปี (365 วัน)
    const expenseQuery = `
      SELECT 
        branch_sync as shopId,
        DAYOFYEAR(doc_datetime) as dayOfYear,
        SUM(total_net_amount) as amount
      FROM purchase_transaction
      WHERE YEAR(doc_datetime) = ?
        AND status_cancel = 0
      GROUP BY branch_sync, DAYOFYEAR(doc_datetime)
    `;
    
    const revenues = await db.query(revenueQuery, [year]);
    const expenses = await db.query(expenseQuery, [year]);
    
    // จัดกลุ่มข้อมูลตามร้าน
    const shopsMap = {};
    
    revenues.forEach(rev => {
      if (!shopsMap[rev.shopId]) {
        shopsMap[rev.shopId] = {
          shopId: rev.shopId,
          shopName: `Shop ${rev.shopId}`,
          dailyDeposits: {},
          dailyWithdraws: {},
          annualDeposit: 0,
          annualWithdraw: 0
        };
      }
      shopsMap[rev.shopId].dailyDeposits[rev.dayOfYear] = rev.amount;
      shopsMap[rev.shopId].annualDeposit += rev.amount;
    });
    
    expenses.forEach(exp => {
      if (!shopsMap[exp.shopId]) {
        shopsMap[exp.shopId] = {
          shopId: exp.shopId,
          shopName: `Shop ${exp.shopId}`,
          dailyDeposits: {},
          dailyWithdraws: {},
          annualDeposit: 0,
          annualWithdraw: 0
        };
      }
      shopsMap[exp.shopId].dailyWithdraws[exp.dayOfYear] = exp.amount;
      shopsMap[exp.shopId].annualWithdraw += exp.amount;
    });
    
    const shops = Object.values(shopsMap);
    
    res.json({
      success: true,
      data: { shops }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});
```

### 3. Shop Daily Records Endpoint

```javascript
// GET /api/dashboard/shops/:shopId/daily
router.get('/shops/:shopId/daily', async (req, res) => {
  try {
    const { shopId } = req.params;
    const { startDate, endDate, days } = req.query;
    
    let dateCondition = '';
    let params = [shopId];
    
    if (startDate && endDate) {
      dateCondition = 'AND DATE(doc_datetime) BETWEEN ? AND ?';
      params.push(startDate, endDate);
    } else if (days) {
      dateCondition = 'AND DATE(doc_datetime) >= DATE_SUB(CURDATE(), INTERVAL ? DAY)';
      params.push(days);
    }
    
    // Query รายรับ
    const revenueQuery = `
      SELECT 
        DATE(doc_datetime) as date,
        DAYOFYEAR(doc_datetime) as dayOfYear,
        SUM(total_net_amount) as revenue
      FROM saleinvoice_transaction
      WHERE branch_sync = ?
        AND status_cancel = 0
        ${dateCondition}
      GROUP BY DATE(doc_datetime)
    `;
    
    // Query รายจ่าย
    const expenseQuery = `
      SELECT 
        DATE(doc_datetime) as date,
        DAYOFYEAR(doc_datetime) as dayOfYear,
        SUM(total_net_amount) as expense
      FROM purchase_transaction
      WHERE branch_sync = ?
        AND status_cancel = 0
        ${dateCondition}
      GROUP BY DATE(doc_datetime)
    `;
    
    const revenues = await db.query(revenueQuery, params);
    const expenses = await db.query(expenseQuery, params);
    
    // รวมข้อมูล
    const records = revenues.map(rev => {
      const exp = expenses.find(e => e.date === rev.date) || { expense: 0 };
      return {
        date: rev.date,
        dayOfYear: rev.dayOfYear,
        revenue: rev.revenue,
        expense: exp.expense,
        profit: rev.revenue - exp.expense
      };
    });
    
    res.json({
      success: true,
      data: {
        shopId,
        shopName: `Shop ${shopId}`,
        records
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});
```

---

## ✅ Checklist การสร้าง API

### Backend (Node.js + Express)
- [ ] สร้าง route `/api/dashboard/daily-summary`
- [ ] สร้าง route `/api/dashboard/shops`
- [ ] สร้าง route `/api/dashboard/shops/:shopId/daily`
- [ ] เชื่อมต่อกับ ClickHouse Database
- [ ] ทดสอบ API ด้วย Postman/cURL
- [ ] เพิ่ม Error Handling
- [ ] เพิ่ม Cache Control Headers
- [ ] เพิ่ม CORS Headers

### Database
- [ ] ตรวจสอบตาราง `saleinvoice_transaction`
- [ ] ตรวจสอบตาราง `purchase_transaction`
- [ ] สร้างตารางร้านค้า (ถ้ายังไม่มี)
- [ ] สร้างตารางเอกสาร (ถ้ายังไม่มี)
- [ ] สร้าง Index สำหรับ Query ที่ใช้บ่อย

### Testing
- [ ] ทดสอบ API ด้วย Mock Data
- [ ] ทดสอบ API ด้วยข้อมูลจริง
- [ ] ทดสอบ Performance (Response Time)
- [ ] ทดสอบ Error Cases (404, 500)

---

## 🚀 วิธีแก้ปัญหาชั่วคราว

### Option 1: ใช้ Mock Data (ในโค้ด Flutter)
ตอนนี้โค้ดมี Mock Data อยู่แล้วใน `_createMockShops()` 
- จะแสดงข้อมูลจำลอง 5 ร้าน
- ใช้ได้ชั่วคราวจนกว่า API จะพร้อม

### Option 2: สร้าง API ใน Backend
1. สร้าง Express Server
2. เชื่อมต่อกับ ClickHouse
3. สร้าง 3 endpoints ตามด้านบน
4. รัน Server ที่ `http://localhost:3000`

### Option 3: ใช้ JSON Server (สำหรับทดสอบ)
```bash
npm install -g json-server
```

สร้างไฟล์ `db.json`:
```json
{
  "daily-summary": {
    "success": true,
    "data": {
      "totalDailyRevenue": 2500000,
      "totalDailyExpense": 1200000,
      "totalDailyProfit": 1300000,
      "shops": []
    }
  },
  "shops": {
    "success": true,
    "data": {
      "shops": []
    }
  }
}
```

รัน:
```bash
json-server --watch db.json --port 3000 --routes routes.json
```

---

## 📞 ติดต่อ

หากต้องการความช่วยเหลือในการสร้าง API:
1. แจ้งว่าใช้ Database อะไร (MySQL, PostgreSQL, ClickHouse)
2. แจ้งว่าใช้ Backend Framework อะไร (Express, NestJS, FastAPI)
3. แจ้งโครงสร้างตารางที่มีอยู่

---

**สรุป:** ต้องสร้าง 3 API endpoints ใน Backend Server ก่อนที่ Dashboard จะทำงานได้ปกติ 🚀
