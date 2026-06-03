class ReturnedItem {
  final String id;
  final String companyId;
  final String returnId;
  final String locationId;
  final String productId;
  final double quantity;
  final String condition; // e.g., 'Resellable', 'Damaged', 'Defective'
  final String reason; // e.g., 'Wrong Size', 'Changed Mind'

  ReturnedItem({
    required this.id,
    required this.companyId,
    required this.returnId,
    required this.locationId,
    required this.productId,
    required this.quantity,
    required this.condition,
    required this.reason,
  });

  factory ReturnedItem.empty() => ReturnedItem(
    id: '',
    companyId: '',
    returnId: '',
    locationId: '',
    productId: '',
    quantity: 0.0,
    condition: 'Resellable',
    reason: '',
  );

  factory ReturnedItem.fromJson(Map<String, dynamic> json) => ReturnedItem(
    id: json['id'] as String,
    companyId: json['company_id'] as String,
    returnId: json['return_id'] as String,
    locationId: json['location_id'] as String,
    productId: json['product_id'] as String,
    quantity: (json['quantity'] as num).toDouble(),
    condition: json['condition'] as String,
    reason: json['reason'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id.isEmpty ? null : id,
    'return_id': returnId.isEmpty ? null : returnId,
    'company_id': companyId,
    'location_id': locationId,
    'product_id': productId,
    'quantity': quantity,
    'condition': condition,
    'reason': reason,
  };
}
