# การแก้ไขปัญหายอดรายวันไม่ตรงกันระหว่างตารางและ Dialog

## ปัญหาที่พบ
ยอดรายวันที่แสดงใน Dialog ไม่ตรงกับตารางหลัก เนื่องจาก:

1. **ตารางหลัก**: ใช้การคำนวณจากข้อมูลรายปี (annual_revenue / 365)
2. **Dialog**: ใช้ข้อมูลจาก Summary API ที่มีค่าต่างกัน

## ตัวอย่างความแตกต่าง:

### Coco Merchant (SHOP000001):
- **ตาราง**: รายรับ ฿4,202,586, รายจ่าย ฿2,252,586, กำไร ฿1,950,000
- **Dialog**: รายรับ ฿17,630, รายจ่าย ฿11,618, กำไร ฿6,012
- **ความแตกต่าง**: รายรับต่างกัน ฿4,184,956

### Tech Galaxy (SHOP000002):
- **ตาราง**: รายรับ ฿3,836,207, รายจ่าย ฿2,056,207, กำไร ฿1,780,000
- **Dialog**: รายรับ ฿18,095, รายจ่าย ฿11,874, กำไร ฿6,221
- **ความแตกต่าง**: รายรับต่างกัน ฿3,818,112

## สาเหตุ

### ตารางหลัก (dashboard_page_new.dart):
```dart
final dailyDeposit = shop.getDailyDeposit(selectedDayOfYear) > 0 
    ? shop.getDailyDeposit(selectedDayOfYear)
    : shop.annualDeposit / 365; // fallback เป็นเฉลี่ยรายวัน
```

### Dialog (shop_detail_dialog.dart):
```dart
// ใช้ข้อมูลจาก API ถ้ามีและไม่เป็นศูนย์
if (dailyShopData.dailyRevenue > 0 || dailyShopData.dailyExpense > 0) {
  dailyDeposit = dailyShopData.dailyRevenue;
  dailyWithdraw = dailyShopData.dailyExpense;
  dailyNet = dailyShopData.dailyProfit;
}
```

## การแก้ไข

### วิธีที่ 1: ให้ Dialog ใช้การคำนวณเดียวกับตาราง (แนะนำ)
```dart
// ใช้การคำนวณแบบเดียวกับตารางหลัก
dailyDeposit = shop.getDailyDeposit(selectedDayOfYear) > 0 
    ? shop.getDailyDeposit(selectedDayOfYear)
    : shop.annualDeposit / 365;

dailyWithdraw = shop.getDailyWithdraw(selectedDayOfYear) > 0
    ? shop.getDailyWithdraw(selectedDayOfYear) 
    : shop.annualWithdraw / 365;

dailyNet = dailyDeposit - dailyWithdraw;

// ไม่ใช้ข้อมูลจาก Summary API สำหรับการแสดงผลหลัก
```

### วิธีที่ 2: ให้ตารางใช้ข้อมูลจาก Summary API
```dart
// ในตารางหลัก ให้ใช้ข้อมูลจาก Summary API ก่อน
final dailyShopData = summary.shops.firstWhere(
  (data) => data.shopId == shop.shopId,
  orElse: () => null,
);

if (dailyShopData != null && dailyShopData.dailyRevenue > 0) {
  dailyDeposit = dailyShopData.dailyRevenue;
  dailyWithdraw = dailyShopData.dailyExpense;
} else {
  // fallback เป็นการคำนวณจากรายปี
}
```

## แนวทางที่แนะนำ

**เลือกวิธีที่ 1** เพราะ:
1. ข้อมูลจาก Summary API อาจเป็นข้อมูลรายวันจริงที่แตกต่างจากค่าเฉลี่ย
2. การใช้ค่าเฉลี่ยรายปีจะให้ความสอดคล้องมากกว่า
3. ผู้ใช้จะเห็นข้อมูลที่ตรงกันในทุกส่วน

## การทดสอบ

หลังจากแก้ไขแล้ว ควรทดสอบ:
1. ✅ ยอดรายวันในตารางและ Dialog ตรงกัน
2. ✅ การเปลี่ยนวันที่ทำงานถูกต้อง
3. ✅ การแสดงผลเป็นจำนวนเต็มพร้อมจุลภาค

## สถานะปัจจุบัน
- ❌ ยอดรายวันไม่ตรงกัน
- ✅ การแสดงผลเป็นจำนวนเต็มแล้ว
- ⏳ รอการแก้ไขให้ใช้การคำนวณเดียวกัน