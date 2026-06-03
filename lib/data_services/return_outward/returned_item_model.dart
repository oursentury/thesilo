class OutwardReturnedItem {
  final String id;
  final String returnId;
  final String productId;
  final double quantity;
  final double unitCost; // The cost at which we bought it
  final String reason; // e.g., 'Damaged on arrival', 'Expired'

  OutwardReturnedItem({
    required this.id,
    required this.returnId,
    required this.productId,
    required this.quantity,
    required this.unitCost,
    required this.reason,
  });

  factory OutwardReturnedItem.fromJson(Map<String, dynamic> json) => OutwardReturnedItem(
        id: json['id'] as String,
        returnId: json['return_id'] as String,
        productId: json['product_id'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        unitCost: (json['unit_cost'] as num? ?? 0.0).toDouble(),
        reason: json['reason'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id.isEmpty ? null : id,
        'return_id': returnId.isEmpty ? null : returnId,
        'product_id': productId,
        'quantity': quantity,
        'unit_cost': unitCost,
        'reason': reason,
      };
}
