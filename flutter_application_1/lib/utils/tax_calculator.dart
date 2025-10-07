/// ฟังก์ชันคำนวณภาษีเงินได้นิติบุคคล
class TaxCalculator {
  /// คำนวณภาษีตามกำไรสุทธิรายปี (สำหรับ SMEs)
  static Map<String, double> calculateTax(double annualProfit) {
    double tax = 0;
    
    if (annualProfit <= 300000) {
      // 0-300,000 บาท ยกเว้นภาษี
      tax = 0;
    } else if (annualProfit <= 3000000) {
      // 300,001-3,000,000 บาท เสียภาษี 10% (SMEs)
      tax = (annualProfit - 300000) * 0.10;
    } else {
      // เกิน 3,000,000 บาท
      // 300,001-3,000,000 เสียภาษี 10%
      // ส่วนที่เกิน 3,000,000 เสียภาษี 20%
      tax = (2700000 * 0.10) + ((annualProfit - 3000000) * 0.20);
    }
    
    final netProfitAfterTax = annualProfit - tax;
    final effectiveTaxRate = annualProfit > 0 ? (tax / annualProfit) * 100 : 0;
    
    return {
      'tax': tax.toDouble(),
      'netProfitAfterTax': netProfitAfterTax.toDouble(),
      'effectiveTaxRate': effectiveTaxRate.toDouble(),
    };
  }
  
  /// ระดับความเสี่ยงภาษี (ใช้เกณฑ์เดิมรายวัน)
  static String getTaxRiskLevel(double annualProfit) {
    // แปลงเป็นรายวันโดยประมาณ (หาร 365)
    final dailyProfit = annualProfit / 365;
    
    if (dailyProfit < 1500000) {
      return 'low'; // ปลอดภัย - ต่ำกว่า 1.5M/วัน
    } else if (dailyProfit <= 1800000) {
      return 'medium'; // เฝ้าระวัง - 1.5M-1.8M/วัน
    } else {
      return 'high'; // ต้องติดตาม - เกิน 1.8M/วัน
    }
  }
  
  /// ข้อความอธิบายระดับความเสี่ยง
  static String getTaxRiskDescription(String riskLevel) {
    switch (riskLevel) {
      case 'low':
        return 'ปลอดภัย - กำไรต่ำกว่า ฿1.5M/วัน';
      case 'medium':
        return 'เฝ้าระวัง - กำไร ฿1.5M-1.8M/วัน';
      case 'high':
        return 'ต้องติดตาม - กำไรเกิน ฿1.8M/วัน';
      default:
        return '';
    }
  }
  
  /// คำนวณภาษีครึ่งปี (ภงด.51)
  static double calculateHalfYearTax(double halfYearProfit) {
    // ประมาณการภาษีทั้งปีจากครึ่งปี
    final estimatedAnnualProfit = halfYearProfit * 2;
    final taxInfo = calculateTax(estimatedAnnualProfit);
    // ภาษีครึ่งปี = ภาษีทั้งปี / 2
    return taxInfo['tax']! / 2;
  }
}
