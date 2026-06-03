class ProductCategory {
  final String id;
  final String companyId;
  final String? parentId; // If null, this is a root category
  final String name;
  final String slug;
  final String? description;
  final int sortOrder;
  final bool isActive;
  final DateTime createdAt;

  ProductCategory({
    required this.id,
    required this.companyId,
    this.parentId,
    required this.name,
    required this.slug,
    this.description,
    required this.sortOrder,
    required this.isActive,
    required this.createdAt,
  });

  /// Factory for initializing a blank category (useful for forms)
  factory ProductCategory.empty() {
    return ProductCategory(
      id: '',
      companyId: '',
      parentId: null,
      name: '',
      slug: '',
      description: null,
      sortOrder: 0,
      isActive: true,
      createdAt: DateTime.now(),
    );
  }

  /// Map Supabase JSON to Dart Object
  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      parentId: json['parent_id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      sortOrder: json['sort_order'] ?? 0,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase Inserts/Updates
  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'company_id': companyId,
      'parent_id': (parentId == null || parentId!.isEmpty) ? null : parentId,
      'name': name,
      'slug': slug,
      'description': description,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }

  /// CopyWith for immutable state management (Riverpod/Bloc)
  ProductCategory copyWith({
    String? id,
    String? companyId,
    String? parentId,
    String? name,
    String? slug,
    String? description,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ProductCategory(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
