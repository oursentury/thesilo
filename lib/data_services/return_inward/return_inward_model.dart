import 'package:thesilo/data_services/return_inward/returned_item_model.dart';
import 'package:uuid/uuid.dart';

class ReturnInward {
  final String id;
  final String companyId;
  final String locationId; // The branch receiving the goods
  final String returnClass;
  final String originalOrderId;
  final String returnNumber; // e.g., RET-1001
  final String customerName;
  final List<ReturnedItem> items;
  final double totalRefundAmount;
  final DateTime createdAt;

  ReturnInward({
    required this.id,
    required this.companyId,
    required this.locationId,
    required this.returnClass,
    required this.originalOrderId,
    required this.returnNumber,
    required this.customerName,
    required this.items,
    required this.totalRefundAmount,
    required this.createdAt,
  });

  factory ReturnInward.empty() => ReturnInward(
    id: const Uuid().v4(),
    companyId: '',
    locationId: '',
    returnClass: '',
    originalOrderId: '',
    returnNumber: '',
    customerName: '',
    items: [],
    totalRefundAmount: 0.0,
    createdAt: DateTime.now(),
  );

  factory ReturnInward.fromJson(Map<String, dynamic> json) => ReturnInward(
    id: json['id'] as String,
    companyId: json['company_id'] as String,
    locationId: json['location_id'] as String,
    returnClass: json['return_class'] as String,
    originalOrderId: json['original_order_id'] as String,
    returnNumber: json['return_number'] ?? '',
    customerName: json['customer_name'] ?? '',
    items:
        (json['items'] as List?)?.map((i) => ReturnedItem.fromJson(i)).toList() ??
        [],
    totalRefundAmount: (json['total_refund_amount'] as num).toDouble(),
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'company_id': companyId,
    'location_id': locationId,
    'return_class': returnClass,
    'original_order_id': originalOrderId,
    'return_number': returnNumber,
    'customer_name': customerName,
    'total_refund_amount': totalRefundAmount,
    'items': items.map((e) => e.toJson()).toList(),
    'created_at': createdAt.toIso8601String(),
  };

  ReturnInward copyWith({
    String? id,
    String? locationId,
    String? returnNumber,
    String? originalOrderId,
    String? returnClass,
    String? customerName,
    List<ReturnedItem>? items,
    double? totalRefundAmount,
    DateTime? createdAt,
  }) => ReturnInward(
    id: id ?? this.id,
    companyId: companyId,
    locationId: locationId ?? this.locationId,
    returnClass: returnClass ?? this.returnClass,
    originalOrderId: originalOrderId ?? this.originalOrderId,
    returnNumber: returnNumber ?? this.returnNumber,
    customerName: customerName ?? this.customerName,
    items: items ?? this.items,
    totalRefundAmount: totalRefundAmount ?? this.totalRefundAmount,
    createdAt: createdAt ?? this.createdAt,
  );
}

enum ReturnClass {
  preSilo('PRE_SILO'),
  postSilo('POST_SILO');

  final String value;

  const ReturnClass(this.value);
}
