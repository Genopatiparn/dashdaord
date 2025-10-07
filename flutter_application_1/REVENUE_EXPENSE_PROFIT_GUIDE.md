# 💰 คู่มือการคำนวณรายรับ รายจ่าย และกำไร

## 📊 ภาพรวม

ระบบนี้คำนวณข้อมูลทางการเงินจาก **3 แหล่งข้อมูลหลัก**:

1. **เอกสารขาย (Sale Invoice)** → รายรับ
2. **เอกสารซื้อ (Purchase)** → รายจ่าย  
3. **การชำระเงิน (Payment)** → กระแสเงินสด

---

## 1️⃣ รายรับ (Revenue/Income)

### 📋 แหล่งข้อมูล
**ตาราง:** `saleinvoice_transaction`

### 🔢 สูตรการคำนวณ

```sql
-- รายรับรายวัน
SELECT 
  branch_sync as shop_id,
  DATE(doc_datetime) as date,
  SUM(total_net_amount) as daily_revenue
FROM saleinvoice_transaction
WHERE status_cancel = 0  -- ไม่นับเอกสารที่ยกเลิก
  AND DATE(doc_datetime) = '2025-10-15'
GROUP BY branch_sync, DATE(doc_datetime)
```

### 📝 คำอธิบาย

**รายรับ** = ยอดขายสินค้า/บริการทั้งหมด

**ประกอบด้วย:**
- `total_value` - มูลค่าสินค้า (ก่อน VAT)
- `total_discount` - ส่วนลด
- `total_vat_value` - ภาษีมูลค่าเพิ่ม (VAT)
- `total_net_amount` - **ยอดสุทธิ (ใช้ตัวนี้)**

**สูตร:**
```
total_net_amount = total_value - total_discount + total_vat_value
```

### 📊 ตัวอย่าง

```json
{
  "doc_no": "CA680930-0002",
  "doc_datetime": "2025-09-30 14:30:00",
  "branch_sync": "000",
  "total_value": xxxxx,      // มูลค่าสินค้า
  "total_discount": xxxx,     // ส่วนลด 5%
  "total_vat_value": xxxx,    // VAT 7%
  "total_net_amount": xxxxxx  // ยอดสุทธิ ✅
}
```

**รายรับ = xxx,xxx บาท**

---

## 2️⃣ รายจ่าย (Expense)

### 📋 แหล่งข้อมูล
**ตาราง:** `purchase_transaction`

### 🔢 สูตรการคำนวณ

```sql
-- รายจ่ายรายวัน
SELECT 
  branch_sync as shop_id,
  DATE(doc_datetime) as date,
  SUM(total_net_amount) as daily_expense
FROM purchase_transaction
WHERE status_cancel = 0  -- ไม่นับเอกสารที่ยกเลิก
  AND DATE(doc_datetime) = '2025-10-15'
GROUP BY branch_sync, DATE(doc_datetime)
```

### 📝 คำอธิบาย

**รายจ่าย** = ต้นทุนการซื้อสินค้า/วัตถุดิบ

**ประกอบด้วย:**
- `total_value` - มูลค่าสินค้าที่ซื้อ (ก่อน VAT)
- `total_discount` - ส่วนลดที่ได้รับ
- `total_vat_value` - VAT ที่จ่าย
- `total_net_amount` - **ยอดสุทธิ (ใช้ตัวนี้)**

**สูตร:**
```
total_net_amount = total_value - total_discount + total_vat_value
```

### 📊 ตัวอย่าง

```json
{
  "doc_no": "PU6810-0022",
  "doc_datetime": "2025-10-15 10:00:00",
  "branch_sync": "000",
  "total_value": xxxxx,       // มูลค่าสินค้าที่ซื้อ
  "total_discount": xxxx,     // ส่วนลดที่ได้รับ 5%
  "total_vat_value": xxxx,    // VAT 7%
  "total_net_amount": xxxxx   // ยอดสุทธิ ✅
}
```

**รายจ่าย = xx,xxx บาท**

---

## 3️⃣ กำไร (Profit)

### 🔢 สูตรการคำนวณ

```
กำไร = รายรับ - รายจ่าย
Profit = Revenue - Expense
```

### 📊 ตัวอย่างการคำนวณ

#### วันที่ 15 ตุลาคม 2025

**ร้าน: ร้านตัวอย่าง**

| รายการ | จำนวน |
|--------|-------|
| รายรับ (ยอดขาย) | X บาท |
| รายจ่าย (ต้นทุน) | Y บาท |
| **กำไร** | **X - Y บาท** |

**การคำนวณ:**
```
กำไร = รายรับ - รายจ่าย
```

---

## 4️⃣ การประเมินสถานะ (Status)

### 🎯 เกณฑ์การประเมิน

| กำไรรายวัน | สถานะ | สี | คำอธิบาย |
|-----------|-------|-----|----------|
| >= เป้าหมายสูง | **ON TARGET** | 🔴 แดง | ยอดเยี่ยม! เกินเป้า |
| เป้าหมายกลาง - เป้าหมายสูง | **BELOW TARGET** | 🟡 เหลือง | ดี แต่ยังไม่ถึงเป้า |
| < เป้าหมายกลาง | **POOR/ABNORMAL** | 🟢 เขียว | ต้องปรับปรุง |

### 📊 ตัวอย่าง

```javascript
const TARGET_HIGH = 1800000;    // เป้าหมายสูง
const TARGET_MEDIUM = 1500000;  // เป้าหมายกลาง

// ร้าน A: กำไรสูง
if (profit >= TARGET_HIGH) {
  status = "ON TARGET";  // 🔴 แดง
}

// ร้าน B: กำไรปานกลาง
if (profit >= TARGET_MEDIUM && profit < TARGET_HIGH) {
  status = "BELOW TARGET";  // 🟡 เหลือง
}

// ร้าน C: กำไรต่ำ
if (profit < TARGET_MEDIUM) {
  status = "POOR/ABNORMAL";  // 🟢 เขียว
}
```

---

## 5️⃣ การคำนวณในระบบ

### 📱 Dashboard (หน้าหลัก)

#### 1. Performance Cards (4 การ์ด)

```dart
// การ์ดที่ 1: ทั้งหมด
totalShops = shops.length;  // จำนวนร้านทั้งหมด

// การ์ดที่ 2: กำไรเกิน 1.8M (สีแดง)
onTargetCount = shops.where((shop) {
  double profit = shop.dailyRevenue - shop.dailyExpense;
  return profit >= 1800000;
}).length;

// การ์ดที่ 3: กำไร 1.5-1.8M (สีเหลือง)
belowTargetCount = shops.where((shop) {
  double profit = shop.dailyRevenue - shop.dailyExpense;
  return profit >= 1500000 && profit < 1800000;
}).length;

// การ์ดที่ 4: กำไรต่ำกว่า 1.5M (สีเขียว)
poorAbnormalCount = shops.where((shop) {
  double profit = shop.dailyRevenue - shop.dailyExpense;
  return profit < 1500000;
}).length;
```

#### 2. ตารางข้อมูล

```dart
// แต่ละแถวในตาราง
for (var shop in shops) {
  double dailyRevenue = shop.dailyRevenue;    // รายรับ
  double dailyExpense = shop.dailyExpense;    // รายจ่าย
  double dailyProfit = dailyRevenue - dailyExpense;  // กำไร
  
  // กำหนดสี
  Color statusColor;
  if (dailyProfit >= 1800000) {
    statusColor = Colors.red;      // ON TARGET
  } else if (dailyProfit >= 1500000) {
    statusColor = Colors.orange;   // BELOW TARGET
  } else {
    statusColor = Colors.green;    // POOR/ABNORMAL
  }
}
```

---

## 6️⃣ ตัวอย่างโครงสร้างข้อมูล

### 📊 ร้านตัวอย่าง (วันที่ 15 ตุลาคม 2025)

#### เอกสารขาย (รายรับ)
```
CA680930-0001: XXX บาท
CA680930-0002: XXX บาท
CA680930-0003: XXX บาท
...
รวม: รายรับรวม
```

#### เอกสารซื้อ (รายจ่าย)
```
PU6810-0022: XXX บาท
PU6810-0023: XXX บาท
PU6810-0024: XXX บาท
...
รวม: รายจ่ายรวม
```

#### สรุป
```
รายรับ:   รายรับรวม
รายจ่าย:  รายจ่ายรวม
─────────────────────────
กำไร:    รายรับ - รายจ่าย ✅

สถานะ: ขึ้นอยู่กับเกณฑ์ที่กำหนด
```

---

## 7️⃣ SQL Queries สำหรับ Backend

### Query 1: รายรับรายวัน
```sql
SELECT 
  branch_sync as shop_id,
  DATE(doc_datetime) as date,
  COUNT(*) as total_documents,
  SUM(total_value) as total_value,
  SUM(total_discount) as total_discount,
  SUM(total_vat_value) as total_vat,
  SUM(total_net_amount) as daily_revenue
FROM saleinvoice_transaction
WHERE status_cancel = 0
  AND DATE(doc_datetime) = '2025-10-15'
GROUP BY branch_sync, DATE(doc_datetime)
ORDER BY daily_revenue DESC;
```

### Query 2: รายจ่ายรายวัน
```sql
SELECT 
  branch_sync as shop_id,
  DATE(doc_datetime) as date,
  COUNT(*) as total_documents,
  SUM(total_value) as total_value,
  SUM(total_discount) as total_discount,
  SUM(total_vat_value) as total_vat,
  SUM(total_net_amount) as daily_expense
FROM purchase_transaction
WHERE status_cancel = 0
  AND DATE(doc_datetime) = '2025-10-15'
GROUP BY branch_sync, DATE(doc_datetime)
ORDER BY daily_expense DESC;
```

### Query 3: กำไรรายวัน (รวม)
```sql
SELECT 
  COALESCE(s.branch_sync, p.branch_sync) as shop_id,
  COALESCE(s.date, p.date) as date,
  COALESCE(s.daily_revenue, 0) as daily_revenue,
  COALESCE(p.daily_expense, 0) as daily_expense,
  COALESCE(s.daily_revenue, 0) - COALESCE(p.daily_expense, 0) as daily_profit
FROM (
  -- รายรับ
  SELECT 
    branch_sync,
    DATE(doc_datetime) as date,
    SUM(total_net_amount) as daily_revenue
  FROM saleinvoice_transaction
  WHERE status_cancel = 0
    AND DATE(doc_datetime) = '2025-10-15'
  GROUP BY branch_sync, DATE(doc_datetime)
) s
FULL OUTER JOIN (
  -- รายจ่าย
  SELECT 
    branch_sync,
    DATE(doc_datetime) as date,
    SUM(total_net_amount) as daily_expense
  FROM purchase_transaction
  WHERE status_cancel = 0
    AND DATE(doc_datetime) = '2025-10-15'
  GROUP BY branch_sync, DATE(doc_datetime)
) p ON s.branch_sync = p.branch_sync AND s.date = p.date
ORDER BY daily_profit DESC;
```

---

## 8️⃣ การคำนวณแบบรายปี

### รายรับรายปี (Annual Revenue)
```sql
SELECT 
  branch_sync as shop_id,
  YEAR(doc_datetime) as year,
  SUM(total_net_amount) as annual_revenue
FROM saleinvoice_transaction
WHERE status_cancel = 0
  AND YEAR(doc_datetime) = 2025
GROUP BY branch_sync, YEAR(doc_datetime);
```

### รายจ่ายรายปี (Annual Expense)
```sql
SELECT 
  branch_sync as shop_id,
  YEAR(doc_datetime) as year,
  SUM(total_net_amount) as annual_expense
FROM purchase_transaction
WHERE status_cancel = 0
  AND YEAR(doc_datetime) = 2025
GROUP BY branch_sync, YEAR(doc_datetime);
```

### กำไรรายปี (Annual Profit)
```
annual_profit = annual_revenue - annual_expense
```

---

## 9️⃣ หมายเหตุสำคัญ

### ⚠️ ข้อควรระวัง

1. **ต้องตรวจสอบ `status_cancel`**
   - `status_cancel = 0` → เอกสารปกติ ✅
   - `status_cancel = 1` → เอกสารยกเลิก ❌ (ไม่นับ)

2. **ใช้ `total_net_amount`**
   - เป็นยอดสุทธิที่รวม VAT และหักส่วนลดแล้ว
   - ไม่ต้องคำนวณเอง

3. **วันที่ต้องตรงกัน**
   - ใช้ `DATE(doc_datetime)` เพื่อเปรียบเทียบวันที่
   - ไม่รวมเวลา

4. **Branch Sync**
   - `branch_sync` = รหัสร้าน/สาขา
   - ต้อง GROUP BY เพื่อแยกข้อมูลแต่ละร้าน

### 💡 Tips

1. **Cache ข้อมูล**
   - ข้อมูลรายวันไม่ค่อยเปลี่ยน
   - สามารถ cache ได้ 5-10 นาที

2. **Index Database**
   - สร้าง index ที่ `doc_datetime`, `branch_sync`, `status_cancel`
   - จะทำให้ query เร็วขึ้น

3. **Pagination**
   - ถ้ามีร้านเยอะ ควรใช้ pagination
   - แสดงทีละ 10-20 ร้าน

---

## 🎯 สรุป

### สูตรหลัก
```
รายรับ (Revenue) = SUM(saleinvoice_transaction.total_net_amount)
รายจ่าย (Expense) = SUM(purchase_transaction.total_net_amount)
กำไร (Profit) = รายรับ - รายจ่าย
```

### เกณฑ์ประเมิน
```
>= เป้าหมายสูง → ON TARGET (แดง)
เป้าหมายกลาง - เป้าหมายสูง → BELOW TARGET (เหลือง)
< เป้าหมายกลาง → POOR/ABNORMAL (เขียว)
```

### ตัวอย่าง
```
ร้านตัวอย่าง (15 ต.ค. 2025)
รายรับ:   X บาท
รายจ่าย:  Y บาท
กำไร:    X - Y บาท
สถานะ: ขึ้นอยู่กับเกณฑ์
```

---

**หวังว่าจะเข้าใจแล้วนะครับ! 💰📊**
