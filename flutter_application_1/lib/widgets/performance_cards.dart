import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';

class PerformanceCards extends StatelessWidget {
  final List<Shop> shops;
  final String? activeFilter;
  final Function(String) onCardTap;
  final List<DailyShopData> dailyShopsData;

  const PerformanceCards({
    super.key,
    required this.shops,
    required this.activeFilter,
    required this.onCardTap,
    required this.dailyShopsData,
  });

  @override
  Widget build(BuildContext context) {
    if (shops.isEmpty) return const SizedBox.shrink();

    final cardData = _calculateCardData();
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      children: [
        // Active Filter Badge
        if (activeFilter != null)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'กรอง: ${_getFilterDisplayName(activeFilter!)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => onCardTap(activeFilter!),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        
        // Performance Cards Grid
        _buildResponsiveCards(context, cardData, screenWidth),
      ],
    );
  }

  Widget _buildResponsiveCards(BuildContext context, Map<String, int> cardData, double screenWidth) {
    // Responsive breakpoints
    int columns;
    double spacing;
    
    if (screenWidth >= 1400) {
      columns = 4;
      spacing = 16;
    } else if (screenWidth >= 1200) {
      columns = 4;
      spacing = 14;
    } else if (screenWidth >= 900) {
      columns = 3;
      spacing = 12;
    } else if (screenWidth >= 600) {
      columns = 2;
      spacing = 10;
    } else {
      columns = 1;
      spacing = 8;
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      childAspectRatio: screenWidth >= 600 ? 2.2 : 3.0,
      children: [
        _buildCard(
          'ทั้งหมด',
          cardData['total']!,
          Icons.store,
          const Color(0xFF6B7280),
          const Color(0xFFF3F4F6),
          'total',
        ),
        _buildCard(
          'เป้าหมาย (≥1.8M)',
          cardData['above18M']!,
          Icons.trending_up,
          const Color(0xFFDC2626),
          const Color(0xFFFEE2E2),
          'above18M',
        ),
        _buildCard(
          'ใกล้เป้าหมาย (1.5-1.8M)',
          cardData['between15to18M']!,
          Icons.warning,
          const Color(0xFFD97706),
          const Color(0xFFFEF3C7),
          'between15to18M',
        ),
        _buildCard(
          'ต่ำกว่าเป้าหมาย (<1.5M)',
          cardData['below15M']!,
          Icons.trending_down,
          const Color(0xFF059669),
          const Color(0xFFD1FAE5),
          'below15M',
        ),
      ],
    );
  }

  Widget _buildCard(
    String title,
    int count,
    IconData icon,
    Color iconColor,
    Color backgroundColor,
    String filterType,
  ) {
    final isActive = activeFilter == filterType;

    return GestureDetector(
      onTap: () => onCardTap(filterType),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isActive ? iconColor.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? iconColor : const Color(0xFFE5E7EB),
            width: isActive ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: backgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 20,
                  ),
                ),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: iconColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isActive ? iconColor : const Color(0xFF1F2937),
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Map<String, int> _calculateCardData() {
    int totalShops = shops.length;
    int above18M = 0;
    int between15to18M = 0;
    int below15M = 0;

    for (var shop in shops) {
      double annualProfit = shop.annualDeposit - shop.annualWithdraw;
      
      if (annualProfit >= 1800000) {
        above18M++;
      } else if (annualProfit >= 1500000) {
        between15to18M++;
      } else {
        below15M++;
      }
    }

    return {
      'total': totalShops,
      'above18M': above18M,
      'between15to18M': between15to18M,
      'below15M': below15M,
    };
  }

  String _getFilterDisplayName(String filterType) {
    switch (filterType) {
      case 'above18M':
        return 'เป้าหมาย (≥1.8M)';
      case 'between15to18M':
        return 'ใกล้เป้าหมาย (1.5-1.8M)';
      case 'below15M':
        return 'ต่ำกว่าเป้าหมาย (<1.5M)';
      case 'total':
        return 'ทั้งหมด';
      default:
        return filterType;
    }
  }
}