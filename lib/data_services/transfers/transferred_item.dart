class TransferredItem {
  final String id;
  final String companyId;
  final String transferId;
  final String productId;
  final double quantity;
  final String itemStatus;

  TransferredItem({
    required this.id,
    required this.companyId,
    required this.transferId,
    required this.productId,
    required this.quantity,
    required this.itemStatus,
  });

  factory TransferredItem.empty() {
    return TransferredItem(
      id: '',
      companyId: '',
      transferId: '',
      productId: '',
      quantity: 0.0,
      itemStatus: '',
    );
  }

  factory TransferredItem.fromJson(Map<String, dynamic> json) => TransferredItem(
        id: json['id'] as String,
        companyId: json['company_id'] as String,
        transferId: json['transfer_id'] as String,
        productId: json['product_id'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        itemStatus: json['item_status'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'transfer_id': transferId,
        'product_id': productId,
        'quantity': quantity,
        'item_status': itemStatus,
      };

  TransferredItem copyWith({
    String? id,
    String? companyId,
    String? transferId,
    String? productId,
    double? quantity,
    String? itemStatus,
  }) =>
      TransferredItem(
        id: id ?? this.id,
        companyId: companyId ?? this.companyId,
        transferId: transferId ?? this.transferId,
        productId: productId ?? this.productId,
        quantity: quantity ?? this.quantity,
        itemStatus: itemStatus ?? this.itemStatus,
      );
}
