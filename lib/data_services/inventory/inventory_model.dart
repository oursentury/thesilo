class InventoryItem {
  final String id;
    final String productId;
    final String locationId;
    final String companyId;
    final double quantityOnHand;
    final double quantityReserved;
    final double reorderLevel;
    final String? binLocation;
    final DateTime? lastRestockedAt;

    // 1. ADD THIS FIELD
    final String productName;

    InventoryItem({
      required this.id,
      required this.productId,
      required this.locationId,
      required this.companyId,
      required this.quantityOnHand,
      required this.quantityReserved,
      required this.reorderLevel,
      this.binLocation,
      this.lastRestockedAt,
      this.productName = 'Unknown', // Default value
    });

    factory InventoryItem.empty() {
      return InventoryItem(
        id: '',
        productId: '',
        locationId: '',
        companyId: '',
        quantityOnHand: 0.0,
        quantityReserved: 0.0,
        reorderLevel: 5.0,
        productName: 'Unknown',
      );
    }

    factory InventoryItem.fromJson(Map<String, dynamic> json) {
      // This looks for the nested 'products' object from our !inner join
      final productData = json['products'] as Map<String, dynamic>?;

      return InventoryItem(
        id: json['id'] ?? '',
        productId: json['product_id'] ?? '',
        locationId: json['location_id'] ?? '',
        companyId: json['company_id'] ?? '',
        quantityOnHand: (json['quantity_on_hand'] as num?)?.toDouble() ?? 0.0,
        quantityReserved: (json['quantity_reserved'] as num?)?.toDouble() ?? 0.0,
        reorderLevel: (json['reorder_level'] as num?)?.toDouble() ?? 5.0,
        binLocation: json['bin_location'],
        lastRestockedAt: json['last_restocked_at'] != null
            ? DateTime.parse(json['last_restocked_at'])
            : null,
        // 2. MAP THE JOINED NAME HERE
        productName: productData?['name'] ?? 'Unknown',
      );
    }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'product_id': productId,
      'location_id': locationId,
      'company_id': companyId,
      'quantity_on_hand': quantityOnHand,
      'quantity_reserved': quantityReserved,
      'reorder_level': reorderLevel,
      'bin_location': binLocation,
    };
  }

  InventoryItem copyWith({
    String? id,
    String? productId,
    String? locationId,
    String? companyId,
    double? quantityOnHand,
    double? quantityReserved,
    double? reorderLevel,
    String? binLocation,
    DateTime? lastRestockedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      locationId: locationId ?? this.locationId,
      companyId: companyId ?? this.companyId,
      quantityOnHand: quantityOnHand ?? this.quantityOnHand,
      quantityReserved: quantityReserved ?? this.quantityReserved,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      binLocation: binLocation ?? this.binLocation,
      lastRestockedAt: lastRestockedAt ?? this.lastRestockedAt,
    );
  }
}
