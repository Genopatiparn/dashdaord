import 'package:flutter/material.dart';

class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalItems;
  final int itemsPerPage;
  final Function(int) onPageChanged;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalItems,
    required this.itemsPerPage,
    required this.onPageChanged,
  });

  int get totalPages => (totalItems / itemsPerPage).ceil();
  int get startIndex => (currentPage - 1) * itemsPerPage + 1;
  int get endIndex => (startIndex + itemsPerPage - 1).clamp(startIndex, totalItems);

  @override
  Widget build(BuildContext context) {
    if (totalItems == 0) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
          ),
        ),
        child: const Text(
          'ไม่มีข้อมูล',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // แสดงข้อมูลจำนวน
          _buildItemsInfo(),
          
          // ปุ่มควบคุมหน้า
          if (totalPages > 1) _buildPageControls(),
        ],
      ),
    );
  }

  Widget _buildItemsInfo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            'แสดง $startIndex-$endIndex',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF374151),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          'จาก $totalItems รายการ',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildPageControls() {
    return Row(
      children: [
        // ปุ่มไปหน้าแรก
        if (currentPage > 2)
          _buildPageButton(
            icon: Icons.first_page,
            onPressed: () => onPageChanged(1),
            tooltip: 'หน้าแรก',
          ),
        
        // ปุ่มหน้าก่อนหน้า
        _buildPageButton(
          icon: Icons.chevron_left,
          onPressed: currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
          tooltip: 'หน้าก่อนหน้า',
        ),
        
        // แสดงหมายเลขหน้าแบบย่อ
        _buildPageNumbers(),
        
        // ปุ่มหน้าถัดไป
        _buildPageButton(
          icon: Icons.chevron_right,
          onPressed: currentPage < totalPages ? () => onPageChanged(currentPage + 1) : null,
          tooltip: 'หน้าถัดไป',
        ),
        
        // ปุ่มไปหน้าสุดท้าย
        if (currentPage < totalPages - 1)
          _buildPageButton(
            icon: Icons.last_page,
            onPressed: () => onPageChanged(totalPages),
            tooltip: 'หน้าสุดท้าย',
          ),
      ],
    );
  }

  Widget _buildPageNumbers() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // หมายเลขหน้าปัจจุบัน
          Text(
            '$currentPage',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF10B981),
            ),
          ),
          Text(
            ' / $totalPages',
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    final isEnabled = onPressed != null;
    
    return Tooltip(
      message: tooltip,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isEnabled 
                  ? Colors.transparent 
                  : const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isEnabled 
                    ? const Color(0xFFD1D5DB) 
                    : const Color(0xFFE5E7EB),
                ),
              ),
              child: Icon(
                icon,
                size: 16,
                color: isEnabled 
                  ? const Color(0xFF374151) 
                  : const Color(0xFFD1D5DB),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Widget สำหรับแสดงข้อมูลสถิติเพิ่มเติม
class PaginationStats extends StatelessWidget {
  final int totalItems;
  final int filteredItems;
  final String? filterType;

  const PaginationStats({
    super.key,
    required this.totalItems,
    required this.filteredItems,
    this.filterType,
  });

  @override
  Widget build(BuildContext context) {
    if (totalItems == filteredItems && filterType == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          if (filterType != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'กรองแล้ว',
                style: TextStyle(
                  fontSize: 10,
                  color: const Color(0xFF10B981),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            filterType != null 
              ? 'แสดง $filteredItems จาก $totalItems รายการ'
              : 'ทั้งหมด $totalItems รายการ',
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
        ],
      ),
    );
  }
}