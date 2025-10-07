# 📊 Dashboard API - ระบบข้อมูลรายรับรายจ่ายรายวัน

## 🎯 ภาพรวมระบบ

API Dashboard นี้จัดการข้อมูลทางการเงินของร้านค้า 25 ร้าน โดยมีข้อมูลครอบคลุมตั้งแต่ **1 มกราคม - 31 ธันวาคม 2025** และแสดงผลตามวันที่ปัจจุบัน (30 กันยายน 2025)

### 🏪 ข้อมูลร้านค้า
- **จำนวนร้าน**: 25 ร้าน (SHOP000001 - SHOP000025)
- **กำไรสุทธิรายวัน**: ไม่เกิน 2,000,000 บาทต่อวัน (วันละไม่เกิน 2 ล้าน)
- **ข้อมูลครอบคลุม**: 365 วัน (1 ม.ค. - 31 ธ.ค. 2025)
- **สถานะปัจจุบัน**: วันที่ 273 (30 กันยายน 2025)

---

## 🛠️ API Endpoints

### 1. GET /api/dashboard/shops
**ดูรายการร้านค้าทั้งหมดพร้อมข้อมูลสรุปรายปี**

```http
GET http://localhost:3000/api/dashboard/shops
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "shops": [
      {
        "shopid": "SHOP000001",
        "shopname": "Coco Merchant",
        "annual_revenue": 4200000,
        "annual_expense": 2250000,
        "annual_profit": 1950000,
        "profit_margin": 46.4,
        "daily_average_revenue": 11507,
        "daily_average_expense": 6164,
        "daily_average_profit": 5342,
        "total_transactions": 42000,
        "active_days": 365,
        "ytd_revenue": 3045000,
        "ytd_expense": 1632900,
        "ytd_profit": 1412100,
        "current_date": "2025-09-30",
        "days_passed": 273
      }
    ],
    "pagination": {
      "currentpage": 1,
      "pagesize": 25,
      "totalrecords": 25
    }
  }
}
```

---

### 2. GET /api/dashboard/shops/:shopid/daily
**ดูข้อมูลรายวันของร้านเฉพาะ (ย้อนหลังได้ตั้งแต่ 1 มกราคม 2025)**

```http
# ดูข้อมูล 30 วันล่าสุด (default)
GET http://localhost:3000/api/dashboard/shops/SHOP000001/daily

# ดูข้อมูลตั้งแต่ต้นปี
GET http://localhost:3000/api/dashboard/shops/SHOP000001/daily?startDate=2025-01-01

# ดูข้อมูลช่วงเดือนกันยายน
GET http://localhost:3000/api/dashboard/shops/SHOP000001/daily?startDate=2025-09-01&endDate=2025-09-30

# ดูข้อมูล 90 วันล่าสุด
GET http://localhost:3000/api/dashboard/shops/SHOP000001/daily?days=90
```

**Parameters:**
- `startDate` (optional): วันที่เริ่มต้น (YYYY-MM-DD, ต่ำสุด: 2025-01-01)
- `endDate` (optional): วันที่สิ้นสุด (YYYY-MM-DD, สูงสุด: 2025-09-30)
- `days` (optional): จำนวนวันย้อนหลัง (default: 30, สูงสุด: 273)

**Response Example:**
```json
{
  "success": true,
  "data": {
    "shopid": "SHOP000001",
    "startDate": "2025-09-01",
    "endDate": "2025-09-30",
    "totalDays": 30,
    "records": [
      {
        "date": "2025-09-01",
        "revenue": 15250,
        "expense": 7125,
        "profit": 8125,
        "transactions": 78,
        "profit_margin": "53.3"
      }
    ],
    "summary": {
      "totalRevenue": 457500,
      "totalExpense": 213750,
      "totalProfit": 243750,
      "totalTransactions": 2340,
      "averageDaily": {
        "revenue": 15250,
        "expense": 7125,
        "profit": 8125,
        "transactions": 78
      },
      "profitMargin": "53.3"
    },
    "yearToDate": {
      "currentDate": "2025-09-30",
      "daysPassed": 273,
      "daysRemaining": 92,
      "projectedAnnualRevenue": 6089750,
      "projectedAnnualProfit": 3253750
    }
  }
}
```

---

### 3. GET /api/dashboard/daily-summary
**ดูสรุปข้อมูลรายวันทุกร้าน**

```http
# ดูข้อมูลวันปัจจุบัน (30 กันยายน 2025)
GET http://localhost:3000/api/dashboard/daily-summary

# ดูข้อมูลวันที่กำหนด
GET http://localhost:3000/api/dashboard/daily-summary?date=2025-09-15
```

**Parameters:**
- `date` (optional): วันที่ต้องการดู (YYYY-MM-DD, default: 2025-09-30)

**Response Example:**
```json
{
  "success": true,
  "data": {
    "date": "2025-09-30",
    "total_shops": 25,
    "total_daily_revenue": 295000,
    "total_daily_expense": 142500,
    "total_daily_profit": 152500,
    "total_daily_transactions": 1875,
    "average_per_shop": {
      "revenue": 11800,
      "expense": 5700,
      "profit": 6100,
      "transactions": 75
    },
    "overall_profit_margin": "51.7",
    "shops": [
      {
        "shopid": "SHOP000001",
        "shopname": "Coco Merchant",
        "daily_revenue": 15250,
        "daily_expense": 7125,
        "daily_profit": 8125,
        "daily_transactions": 78,
        "profit_margin": "53.3",
        "date": "2025-09-30"
      }
    ]
  }
}
```

---

### 4. GET /api/dashboard/summary
**ดูสรุปข้อมูลโดยรวมทั้งระบบ**

```http
GET http://localhost:3000/api/dashboard/summary
```

**Response Example:**
```json
{
  "success": true,
  "data": {
    "totalshop": 25,
    "total_annual_revenue": 105000000,
    "total_annual_expense": 56250000,
    "total_annual_profit": 48750000,
    "average_revenue_per_shop": 4200000,
    "average_profit_per_shop": 1950000,
    "overall_profit_margin": 46.4,
    "total_yearly_transactions": 1050000,
    "current_date": "2025-09-30",
    "days_passed": 273,
    "days_remaining": 92,
    "ytd_performance": {
      "total_ytd_revenue": 76125000,
      "total_ytd_profit": 35343750,
      "completion_percentage": 74.8
    },
    "top_performing_shops": [
      {
        "shopid": "SHOP000003",
        "shopname": "Fashion World",
        "annual_profit": 1900000,
        "profit_margin": 42.2
      }
    ]
  }
}
```

---

## 📈 ข้อมูลเด่น

### 🎯 เป้าหมายทางการเงิน
- **กำไรสุทธิสูงสุดต่อร้าน**: วันละไม่เกิน 2,000,000 บาท (2 ล้านบาทต่อวัน)
- **อัตรากำไรเฉลี่ย**: 40-50%
- **รายได้รวมทั้งระบบ**: ~105 ล้านบาท/ปี

### 📊 สถิติปัจจุบัน (30 กันยายน 2025)
- **วันที่ผ่านไป**: 273 วัน (74.8% ของปี)
- **วันที่เหลือ**: 92 วัน
- **ข้อมูลครอบคลุม**: มกราคม - กันยายน 2025

### 🏆 ร้านค้าชั้นนำ
1. **Fashion World** - กำไร 1,900,000 บาท
2. **Home & Garden** - กำไร 1,850,000 บาท  
3. **Beauty Store** - กำไร 1,700,000 บาท

---

## 🧪 การทดสอบ API

### ใช้ curl:
```bash
# 1. ดูรายการร้านค้าทั้งหมด
curl -X GET "http://localhost:3000/api/dashboard/shops"

# 2. ดูข้อมูลรายวันร้าน Coco Merchant (ตั้งแต่ต้นปี)
curl -X GET "http://localhost:3000/api/dashboard/shops/SHOP000001/daily?startDate=2025-01-01"

# 3. ดูข้อมูลรายวันช่วง 7 วันล่าสุด
curl -X GET "http://localhost:3000/api/dashboard/shops/SHOP000001/daily?days=7"

# 4. ดูสรุปข้อมูลรายวันวันปัจจุบัน
curl -X GET "http://localhost:3000/api/dashboard/daily-summary"

# 5. ดูสรุปข้อมูลโดยรวม
curl -X GET "http://localhost:3000/api/dashboard/summary"
```

### ใช้ Postman:
1. Import collection จาก URL: `http://localhost:3000/api`
2. ทดสอบ endpoints ตามลำดับข้างต้น
3. ปรับ parameters ตามต้องการ

---

## ⚙️ การรันเซิร์ฟเวอร์

```bash
# 1. ติดตั้ง dependencies
npm install

# 2. รันเซิร์ฟเวอร์
npm start
# หรือ
node server.js

# 3. เซิร์ฟเวอร์จะรันที่
# - Local: http://localhost:3000
# - Network: http://192.168.x.x:3000
```

---

## 🔧 ข้อมูลเทคนิค

### โครงสร้างไฟล์
```
dashboardapi/
├── src/
│   ├── dashboard/
│   │   ├── shops_daily.json     # ข้อมูลร้านค้า
│   │   └── summary              # ข้อมูลสรุป
│   ├── routes/
│   │   └── dashboard.js         # API endpoints
│   └── controllers/
└── server.js                    # เซิร์ฟเวอร์หลัก
```

### Features
✅ **ข้อมูล 365 วัน**: ครอบคลุมทั้งปี 2025  
✅ **Real-time Data**: แสดงข้อมูลตามวันที่ปัจจุบัน  
✅ **Flexible Queries**: เลือกช่วงวันที่ได้ตามต้องการ  
✅ **Year-to-Date**: คำนวณสถิติ YTD อัตโนมัติ  
✅ **Performance Tracking**: ติดตามผลงานแต่ละร้าน  
✅ **Profit Control**: กำไรวันละไม่เกิน 2M ต่อร้าน (วันละไม่เกิน 2 ล้าน)  

---

## 📞 ติดต่อ & สนับสนุน

สำหรับคำถามหรือปัญหาการใช้งาน กรุณาติดต่อทีมพัฒนา

**Happy Coding! 🚀**