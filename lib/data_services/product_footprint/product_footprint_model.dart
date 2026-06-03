class ProductFootprint {
  final String id;
  final String companyId;
  final String productId;
  final String locationId;
  final String actorId;
  final String operationType;
  final double quantityBefore;
  final double quantityChange;
  final double quantityAfter;
  final String? notes;
  final DateTime createdAt;

  ProductFootprint({
    required this.id,
    required this.companyId,
    required this.productId,
    required this.locationId,
    required this.actorId,
    required this.operationType,
    required this.quantityBefore,
    required this.quantityChange,
    required this.quantityAfter,
    this.notes,
    required this.createdAt,
  });

  /// Factory for initializing a blank entry (useful for UI state)
  factory ProductFootprint.empty() {
    return ProductFootprint(
      id: '',
      companyId: '',
      productId: '',
      locationId: '',
      actorId: '',
      operationType: 'ADJUSTMENT',
      quantityBefore: 0.0,
      quantityChange: 0.0,
      quantityAfter: 0.0,
      notes: null,
      createdAt: DateTime.now(),
    );
  }

  /// Map Supabase JSON to Dart Object
  factory ProductFootprint.fromJson(Map<String, dynamic> json) {
    return ProductFootprint(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      productId: json['product_id'] ?? '',
      locationId: json['location_id'] ?? '',
      actorId: json['actor_id'] ?? '',
      operationType: json['operation_type'] ?? '',
      quantityBefore: (json['quantity_before'] as num).toDouble(),
      quantityChange: (json['quantity_change'] as num).toDouble(),
      quantityAfter: (json['quantity_after'] as num).toDouble(),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase Inserts
  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'company_id': companyId,
      'product_id': productId,
      'location_id': locationId,
      'actor_id': actorId,
      'operation_type': operationType,
      'quantity_before': quantityBefore,
      'quantity_change': quantityChange,
      'quantity_after': quantityAfter,
      'notes': notes,
      // Note: created_at is usually handled by the database DEFAULT
    };
  }

  /// The copyWith method for immutable state updates
  ProductFootprint copyWith({
    String? id,
    String? companyId,
    String? productId,
    String? locationId,
    String? actorId,
    String? operationType,
    double? quantityBefore,
    double? quantityChange,
    double? quantityAfter,
    String? notes,
    DateTime? createdAt,
  }) {
    return ProductFootprint(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      productId: productId ?? this.productId,
      locationId: locationId ?? this.locationId,
      actorId: actorId ?? this.actorId,
      operationType: operationType ?? this.operationType,
      quantityBefore: quantityBefore ?? this.quantityBefore,
      quantityChange: quantityChange ?? this.quantityChange,
      quantityAfter: quantityAfter ?? this.quantityAfter,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
