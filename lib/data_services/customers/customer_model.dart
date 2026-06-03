class Customer {
  final String id;
  final String companyId;
  final String name;
  final String customerType;
  final String? email;
  final String? phone;
  final String? address;
  final String? taxId;
  final DateTime createdAt;
  final Map<String, dynamic> metadata;

  // --- Computed Stats (Synced to your SQL View columns) ---
  final int totalSalesCount;    // Matches 'total_sales_count'
  final int totalItemsBought;   // Matches 'net_items_held'
  final double totalValueSpent; // Matches 'net_value_spent'
  final DateTime? lastPurchaseDate; // Matches 'last_purchase_date'

  Customer({
    required this.id,
    required this.companyId,
    required this.name,
    required this.customerType,
    this.email,
    this.phone,
    this.address,
    this.taxId,
    required this.createdAt,
    this.metadata = const {},
    this.totalSalesCount = 0,
    this.totalItemsBought = 0,
    this.totalValueSpent = 0.0,
    this.lastPurchaseDate,
  });

  factory Customer.empty() {
    return Customer(
      id: '',
      companyId: '',
      name: '',
      customerType: CustomerType.walkInCustomer.value,
      createdAt: DateTime.now(),
      email: null,
      phone: null,
      address: null,
      taxId: null,
      metadata: const {},
    );
  }

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      companyId: json['company_id'] as String,
      name: json['name'] as String,
      // Use fallbacks for fields that might be null in the view
      customerType: json['customer_type'] as String? ?? 'Walk-In',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      taxId: json['tax_id'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},

      // Mapping directly from the View columns in your screenshot
      totalSalesCount: json['total_sales_count'] as int? ?? 0,
      totalItemsBought: json['net_items_held'] as int? ?? 0,
      totalValueSpent: (json['net_value_spent'] as num? ?? 0.0).toDouble(),
      lastPurchaseDate: json['last_purchase_date'] != null
          ? DateTime.parse(json['last_purchase_date'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'name': name,
      'customer_type': customerType,
      'email': email,
      'phone': phone,
      'address': address,
      'tax_id': taxId,
      'metadata': metadata,
    };
  }

  Customer copyWith({
    String? id,
    String? companyId,
    String? name,
    String? customerType,
    String? email,
    String? phone,
    String? address,
    String? taxId,
    int? totalSalesCount,
    int? totalItemsBought,
    double? totalValueSpent,
    DateTime? lastPurchaseDate,
    Map<String, dynamic>? metadata,
  }) {
    return Customer(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      customerType: customerType ?? this.customerType,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      taxId: taxId ?? this.taxId,
      createdAt: createdAt,
      metadata: metadata ?? this.metadata,
      totalSalesCount: totalSalesCount ?? this.totalSalesCount,
      totalItemsBought: totalItemsBought ?? this.totalItemsBought,
      totalValueSpent: totalValueSpent ?? this.totalValueSpent,
      lastPurchaseDate: lastPurchaseDate ?? this.lastPurchaseDate,
    );
  }
}

enum CustomerType {
  walkInCustomer("WALK-IN::INDIVIDUAL"),
  walkInCompany("WALK-IN::COMPANY"),
  registeredCustomer("REGISTERED::INDIVIDUAL"),
  registeredCompany("REGISTERED::COMPANY");

  final String value;

  const CustomerType(this.value);

}
