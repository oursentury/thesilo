class Product {
  final String id;
  final String companyId;
  final String name;
  final String slug;
  final String? description;
  final String skuBase;
  final String categoryId;
  final String unitOfMeasurement;
  final List<String>? images;
  final double unitPrice;
  final double inputTaxRate;
  final double? costPrice;
  final DateTime createdAt;
  final bool isActive;

  Product({
    required this.id,
    required this.companyId,
    required this.name,
    required this.slug,
    this.description,
    required this.skuBase,
    required this.categoryId,
    required this.unitOfMeasurement,
    this.images,
    required this.unitPrice,
    required this.inputTaxRate,
    this.costPrice,
    required this.createdAt,
    required this.isActive,
  });

  factory Product.empty() {
    return Product(
      id: '',
      companyId: '',
      name: '',
      slug: '',
      description: null,
      skuBase: '',
      categoryId: '',
      unitOfMeasurement: '',
      images: null,
      unitPrice: 0.0,
      inputTaxRate: 0.0,
      costPrice: 0.0,
      createdAt: DateTime.now(),
      isActive: true,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      skuBase: json['sku_base'] ?? '',
      categoryId: json['category_id'] ?? '',
      unitOfMeasurement: json['unit_of_measurement'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      unitPrice: (json['unit_price'] as num).toDouble(),
      inputTaxRate: (json['input_tax_rate'] as num).toDouble(),
      costPrice: json['cost_price'] != null
          ? (json['cost_price'] as num).toDouble()
          : 0.0,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'company_id': companyId,
      'name': name,
      'slug': slug,
      'description': description,
      'sku_base': skuBase,
      'category_id': categoryId,
      'unit_of_measurement': unitOfMeasurement,
      'images': images,
      'unit_price': unitPrice,
      'input_tax_rate': inputTaxRate,
      'cost_price': costPrice,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Product copyWith({
    String? id,
    String? companyId,
    String? name,
    String? slug,
    String? description,
    String? skuBase,
    String? categoryId,
    String? unitOfMeasurement,
    List<String>? images,
    double? unitPrice,
    double? inputTaxRate,
    double? costPrice,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      skuBase: skuBase ?? this.skuBase,
      unitOfMeasurement: unitOfMeasurement ?? this.unitOfMeasurement,
      categoryId: categoryId ?? this.categoryId,
      images: images ?? this.images,
      unitPrice: unitPrice ?? this.unitPrice,
      inputTaxRate: inputTaxRate ?? this.inputTaxRate,
      costPrice: costPrice ?? this.costPrice,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
