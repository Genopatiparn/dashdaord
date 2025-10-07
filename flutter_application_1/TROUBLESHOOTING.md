# 🔧 แก้ปัญหา: ข้อมูลไม่มา

## 🎯 อาการ

- ❌ หน้า Dashboard ไม่แสดงข้อมูล
- ❌ ตารางว่างเปล่า
- ❌ แสดง Loading ตลอดเวลา
- ❌ แสดง Error Message

---

## 🔍 วิธีตรวจสอบปัญหา

### ขั้นตอนที่ 1: ตรวจสอบ Backend Server

#### 1.1 ตรวจสอบว่า Backend ทำงานอยู่หรือไม่

```bash
# เปิด Browser ไปที่
http://localhost:3000/api

# ถ้าเห็น
- "Cannot GET /api" → Backend ทำงานอยู่ ✅
- "This site can't be reached" → Backend ไม่ทำงาน ❌
```

#### 1.2 รัน Backend Server

```bash
# ไปที่โฟลเดอร์ Backend
cd path/to/backend

# รัน Server
npm start
# หรือ
node server.js
# หรือ
npm run dev
```

#### 1.3 ตรวจสอบ Port

```bash
# ตรวจสอบว่า Port 3000 ถูกใช้งานหรือไม่
# Windows
netstat -ano | findstr :3000

# ถ้าไม่มีอะไร → Backend ไม่ทำงาน
# ถ้ามี → Backend ทำงานอยู่
```

---

### ขั้นตอนที่ 2: ทดสอบ API

#### 2.1 ใช้ไฟล์ทดสอบ

```bash
# รันไฟล์ทดสอบ
dart run flutter_application_1/test_api_connection.dart
```

**ผลลัพธ์ที่ควรเห็น:**
```
🔍 กำลังทดสอบการเชื่อมต่อ API...

📡 ทดสอบที่ 1: ตรวจสอบ API Server
   URL: http://localhost:3000/api
   ✅ API Server ทำงานอยู่ (Status: 404)

📊 ทดสอบที่ 2: Dashboard Shops API
   URL: http://localhost:3000/api/dashboard/shops
   Status: 200
   ✅ API ทำงานสำเร็จ
   📦 Response:
      - success: true
      - จำนวนร้าน: 1
      - ร้านแรก: Shop 000
```

#### 2.2 ใช้ Postman หรือ Browser

```bash
# ทดสอบใน Browser
http://localhost:3000/api/dashboard/shops

# ควรเห็น JSON Response
{
  "success": true,
  "data": {
    "shops": [...]
  }
}
```

---

### ขั้นตอนที่ 3: ตรวจสอบ Flutter App

#### 3.1 ดู Console Log

```dart
// ใน dashboard_page_new.dart มี print statements
print('📅 Using day of year: $selectedDayOfYear');
print('🏪 Total shops: ${shopsData.length}');
print('💰 Total Daily Deposit: $dailyDeposit');
```

**ดู Console:**
- ถ้าเห็น log → API ทำงาน แต่อาจมีปัญหาการแสดงผล
- ถ้าไม่เห็น log → API ไม่ทำงาน

#### 3.2 ตรวจสอบ Error Message

```dart
// ถ้ามี error จะแสดงใน UI
if (error != null) {
  return Center(
    child: Text('เกิดข้อผิดพลาด: $error'),
  );
}
```

---

## 🛠️ วิธีแก้ปัญหา

### ปัญหาที่ 1: Backend ไม่ทำงาน

**อาการ:**
```
❌ Connection timeout - Check if API server is running
❌ Failed to load shops: Status 0
```

**วิธีแก้:**
```bash
# 1. ไปที่โฟลเดอร์ Backend
cd path/to/backend

# 2. ติดตั้ง dependencies (ถ้ายังไม่ได้ติดตั้ง)
npm install

# 3. รัน Server
npm start

# 4. ตรวจสอบว่าทำงาน
# เปิด Browser: http://localhost:3000/api
```

---

### ปัญหาที่ 2: API Endpoint ไม่พบ (404)

**อาการ:**
```
❌ Failed to load shops: Status 404
❌ API Endpoint ไม่พบ
```

**วิธีแก้:**

#### ตรวจสอบ Backend Routes

```javascript
// ใน Backend server.js หรือ routes.js
// ต้องมี routes เหล่านี้:

app.get('/api/dashboard/shops', (req, res) => {
  // ...
});

app.get('/api/dashboard/daily-summary', (req, res) => {
  // ...
});

app.get('/api/sales', (req, res) => {
  // ...
});

app.get('/api/purchases', (req, res) => {
  // ...
});
```

#### ตรวจสอบ Base URL

```dart
// ใน lib/services/api_service.dart
static const String baseUrl = 'http://localhost:3000/api';

// ต้องตรงกับ Backend
// ถ้า Backend ใช้ port อื่น เช่น 8080
static const String baseUrl = 'http://localhost:8080/api';
```

---

### ปัญหาที่ 3: CORS Error

**อาการ:**
```
❌ Access to XMLHttpRequest has been blocked by CORS policy
```

**วิธีแก้:**

```javascript
// ใน Backend server.js
const cors = require('cors');

app.use(cors({
  origin: '*', // หรือระบุ origin ที่อนุญาต
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));
```

---

### ปัญหาที่ 4: ข้อมูลว่างเปล่า

**อาการ:**
```
✅ API ทำงาน แต่ shops = []
✅ Status 200 แต่ไม่มีข้อมูล
```

**วิธีแก้:**

#### ตรวจสอบ Database

```sql
-- ตรวจสอบว่ามีข้อมูลในตาราง
SELECT COUNT(*) FROM saleinvoice_transaction;
SELECT COUNT(*) FROM purchase_transaction;

-- ถ้า COUNT = 0 → ไม่มีข้อมูล
-- ต้อง import ข้อมูลเข้า Database
```

#### ตรวจสอบ Query

```javascript
// ใน Backend
// ตรวจสอบว่า query ถูกต้องหรือไม่
const query = `
  SELECT 
    branch_sync as shop_id,
    SUM(total_net_amount) as total
  FROM saleinvoice_transaction
  WHERE status_cancel = 0
  GROUP BY branch_sync
`;

// ลอง run query ใน Database โดยตรง
```

---

### ปัญหาที่ 5: Timeout

**อาการ:**
```
❌ Connection timeout
❌ Request took too long
```

**วิธีแก้:**

#### เพิ่ม Timeout

```dart
// ใน lib/services/api_service.dart
.timeout(
  const Duration(seconds: 60), // เพิ่มจาก 30 เป็น 60 วินาที
  onTimeout: () {
    throw Exception('Connection timeout');
  },
)
```

#### ตรวจสอบ Network

```bash
# Ping localhost
ping localhost

# ตรวจสอบ Firewall
# ปิด Firewall ชั่วคราวเพื่อทดสอบ
```

---

### ปัญหาที่ 6: JSON Parse Error

**อาการ:**
```
❌ FormatException: Unexpected character
❌ Failed to decode JSON
```

**วิธีแก้:**

#### ตรวจสอบ Response

```dart
// เพิ่ม debug log
print('Response body: ${response.body}');

// ตรวจสอบว่า response เป็น JSON จริงหรือไม่
// ถ้าเป็น HTML → Backend error
// ถ้าเป็น plain text → Backend ส่งผิด format
```

#### แก้ไข Backend

```javascript
// ต้อง return JSON
res.json({
  success: true,
  data: { ... }
});

// ไม่ใช่
res.send('OK'); // ❌ ผิด
```

---

## 📋 Checklist การตรวจสอบ

### Backend
- [ ] Backend Server ทำงานอยู่
- [ ] Port 3000 เปิดอยู่
- [ ] Routes ถูกต้อง
- [ ] CORS ตั้งค่าแล้ว
- [ ] Database เชื่อมต่อได้
- [ ] มีข้อมูลใน Database

### Frontend
- [ ] Base URL ถูกต้อง
- [ ] Import ApiService แล้ว
- [ ] ไม่มี syntax error
- [ ] Network permission (ถ้าเป็น mobile)

### Network
- [ ] Localhost ทำงาน
- [ ] Firewall ไม่บล็อก
- [ ] Antivirus ไม่บล็อก

---

## 🔧 คำสั่งที่มีประโยชน์

### ทดสอบ API
```bash
# ทดสอบด้วย curl
curl http://localhost:3000/api/dashboard/shops

# ทดสอบด้วย Dart
dart run flutter_application_1/test_api_connection.dart
```

### ตรวจสอบ Backend
```bash
# ดู Backend logs
npm start

# ดู error logs
npm run dev
```

### ตรวจสอบ Database
```sql
-- ตรวจสอบข้อมูล
SELECT * FROM saleinvoice_transaction LIMIT 10;
SELECT * FROM purchase_transaction LIMIT 10;

-- นับจำนวน
SELECT COUNT(*) FROM saleinvoice_transaction;
```

---

## 📞 ขั้นตอนการขอความช่วยเหลือ

ถ้าแก้ไขแล้วยังไม่ได้ ให้รวบรวมข้อมูลเหล่านี้:

1. **ผลการทดสอบ API**
   ```bash
   dart run flutter_application_1/test_api_connection.dart
   ```

2. **Backend Logs**
   ```
   คัดลอก error message จาก Backend console
   ```

3. **Flutter Console Logs**
   ```
   คัดลอก error message จาก Flutter console
   ```

4. **Screenshot**
   - หน้าจอที่เกิดปัญหา
   - Error message

5. **Environment**
   - OS: Windows/Mac/Linux
   - Flutter version: `flutter --version`
   - Dart version: `dart --version`
   - Backend: Node.js version

---

## 🎯 สรุป

### ลำดับการตรวจสอบ:
1. ✅ Backend ทำงานหรือไม่
2. ✅ API Endpoint ถูกต้องหรือไม่
3. ✅ Database มีข้อมูลหรือไม่
4. ✅ Network เชื่อมต่อได้หรือไม่
5. ✅ Frontend เรียก API ถูกต้องหรือไม่

### วิธีแก้ปัญหาทั่วไป:
1. 🔄 Restart Backend Server
2. 🔄 Restart Flutter App
3. 🔄 Clear Cache
4. 🔄 Rebuild Flutter App

---

**สร้างเมื่อ:** 6 ตุลาคม 2025  
**อัพเดทล่าสุด:** 6 ตุลาคม 2025
