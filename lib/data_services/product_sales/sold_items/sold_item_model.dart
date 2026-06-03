class SoldItem {
  final String id;
  final String companyId;
  final String locationId;
  final String saleId;
  final String productId;
  final String description; // Captured at sale time
  final double quantity;
  final double unitPrice; // Captured at sale time
  final double taxRate; // e.g., 0.075 for 7.5%
  final double discount;

  SoldItem({
    required this.id,
    required this.companyId,
    required this.locationId,
    required this.saleId,
    required this.productId,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    this.taxRate = 0.0,
    this.discount = 0.0,
  });

  double get subtotal => quantity * unitPrice;
  double get taxAmount => (subtotal - discount) * taxRate;
  double get total => (subtotal - discount) + taxAmount;



  factory SoldItem.fromJson(Map<String, dynamic> json) {
    return SoldItem(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      locationId: json['location_id'] as String,
      saleId: json['sale_id'] as String,
      productId: json['product_id'] as String,
      description: json['description'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unitPrice: (json['unit_price'] as num).toDouble(),
      taxRate: (json['tax_rate'] as num? ?? 0.0).toDouble(),
      discount: (json['discount'] as num? ?? 0.0).toDouble(),
    );
  }

  factory SoldItem.empty() {
    return SoldItem(
      id: '',
      companyId: '',
      locationId: '',
      saleId: '',
      productId: '',
      description: '',
      quantity: 0.0,
      unitPrice: 0.0,
      taxRate: 0.0,
      discount: 0.0,
    );
  }

  SoldItem copyWith({
    String? id,
    String? companyId,
    String? locationId,
    String? saleId,
    String? productId,
    String? description,
    double? quantity,
    double? unitPrice,
    double? taxRate,
    double? discount,
  }) {
    return SoldItem(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      locationId: locationId ?? this.locationId,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
      discount: discount ?? this.discount,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'sale_id': saleId,
    'product_id': productId,
    'location_id': locationId,
    'company_id': companyId,
    'description': description,
    'quantity': quantity,
    'unit_price': unitPrice,
    'tax_rate': taxRate,
    'discount': discount,
  };
}
