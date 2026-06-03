import 'package:thesilo/data_services/return_outward/returned_item_model.dart';
import 'package:uuid/uuid.dart';

class ReturnOutward {
  final String id;
  final String companyId;
  final String locationId; // The branch sending goods back
  final String supplierId;
  final String? originalPoId; // Optional link to the original Purchase Order
  final String returnNumber; // e.g., RET-OUT-1001
  final String supplierName;
  final List<OutwardReturnedItem> items;
  final double totalDebitAmount; // Amount to be credited/refunded by supplier
  final String status; // e.g., 'Pending', 'Shipped', 'Completed'
  final DateTime createdAt;

  ReturnOutward({
    required this.id,
    required this.companyId,
    required this.locationId,
    required this.supplierId,
    this.originalPoId,
    required this.returnNumber,
    required this.supplierName,
    required this.items,
    required this.totalDebitAmount,
    required this.status,
    required this.createdAt,
  });

  factory ReturnOutward.empty() => ReturnOutward(
        id: const Uuid().v4(),
        companyId: '',
        locationId: '',
        supplierId: '',
        originalPoId: '',
        returnNumber: '',
        supplierName: '',
        items: [],
        totalDebitAmount: 0.0,
        status: 'Pending',
        createdAt: DateTime.now(),
      );

  factory ReturnOutward.fromJson(Map<String, dynamic> json) => ReturnOutward(
        id: json['id'] as String,
        companyId: json['company_id'] as String,
        locationId: json['location_id'] as String,
        supplierId: json['supplier_id'] as String,
        originalPoId: json['original_po_id'] as String?,
        returnNumber: json['return_number'] ?? '',
        supplierName: json['supplier_name'] ?? '',
        items: (json['items'] as List?)
                ?.map((i) => OutwardReturnedItem.fromJson(i))
                .toList() ?? [],
        totalDebitAmount: (json['total_debit_amount'] as num? ?? 0.0).toDouble(),
        status: json['status'] ?? 'Pending',
        createdAt: DateTime.parse(json['created_at']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'location_id': locationId,
        'supplier_id': supplierId,
        'original_po_id': originalPoId,
        'return_number': returnNumber,
        'supplier_name': supplierName,
        'total_debit_amount': totalDebitAmount,
        'status': status,
        'items': items.map((e) => e.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
      };
}
