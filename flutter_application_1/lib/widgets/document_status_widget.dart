import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';

class DocumentStatusWidget extends StatelessWidget {
  final Shop shop;
  final DateTime selectedDate;

  const DocumentStatusWidget({
    super.key,
    required this.shop,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final hasAnyDocument = shop.hasAnyDocument;
    final hasAllDocuments = shop.hasAllDocuments;
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.description,
                    color: Color(0xFFF59E0B),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'สถานะเอกสาร',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: !hasAnyDocument
                ? _buildNoDataState()
                : _buildDocumentStatusContent(hasAllDocuments, hasAnyDocument),
          ),
        ],
      ),
    );
  }

  Widget _buildNoDataState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.inbox,
              size: 48,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 12),
            const Text(
              'ยังไม่มีข้อมูลเอกสาร',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentStatusContent(bool hasAllDocuments, bool hasAnyDocument) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // สถานะโดยรวม
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: hasAllDocuments
                ? const Color(0xFF10B981).withValues(alpha: 0.1)
                : hasAnyDocument
                    ? const Color(0xFFF59E0B).withValues(alpha: 0.1)
                    : const Color(0xFFEF4444).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: hasAllDocuments
                  ? const Color(0xFF10B981)
                  : hasAnyDocument
                      ? const Color(0xFFF59E0B)
                      : const Color(0xFFEF4444),
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasAllDocuments
                    ? Icons.check_circle
                    : hasAnyDocument
                        ? Icons.warning
                        : Icons.cancel,
                color: hasAllDocuments
                    ? const Color(0xFF10B981)
                    : hasAnyDocument
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFEF4444),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasAnyDocument
                          ? hasAllDocuments
                              ? 'อัพโหลดครบถ้วน'
                              : 'อัพโหลดไม่ครบ'
                          : 'ยังไม่ได้อัพโหลด',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: hasAllDocuments
                            ? const Color(0xFF10B981)
                            : hasAnyDocument
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFFEF4444),
                      ),
                    ),
                    if (hasAnyDocument && shop.documentPeriod != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'ประเภท: ${shop.documentPeriod == "daily" ? "รายวัน" : "รายสัปดาห์"}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasAnyDocument)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: hasAllDocuments
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${shop.documentCount}/3',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        ),

        if (hasAnyDocument) ...[
          const SizedBox(height: 16),
          const Text(
            'รายละเอียดเอกสาร',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151),
            ),
          ),
          const SizedBox(height: 12),

          // รายการเอกสาร
          _buildDocumentItem(
            'รายรับ',
            shop.hasRevenueDoc ?? false,
            shop.revenueFileName,
            Icons.arrow_upward,
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 8),
          _buildDocumentItem(
            'รายจ่าย',
            shop.hasExpenseDoc ?? false,
            shop.expenseFileName,
            Icons.arrow_downward,
            const Color(0xFFEF4444),
          ),
          const SizedBox(height: 8),
          _buildDocumentItem(
            'กำไร',
            shop.hasProfitDoc ?? false,
            shop.profitFileName,
            Icons.trending_up,
            const Color(0xFF3B82F6),
          ),
        ],
      ],
    );
  }

  Widget _buildDocumentItem(
    String label,
    bool hasDocument,
    String? fileName,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasDocument
              ? color.withValues(alpha: 0.3)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF374151),
                  ),
                ),
                if (fileName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    fileName,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7280),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Icon(
            hasDocument ? Icons.check_circle : Icons.cancel,
            color: hasDocument ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
            size: 20,
          ),
        ],
      ),
    );
  }
}
