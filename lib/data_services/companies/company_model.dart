import 'package:thesilo/shared_resources.dart';

class Company {
  final String id;
  final String ownerId;
  final String name;
  final String slug;
  final String? description;
  final String? logoUrl;
  final String? businessEmail;
  final String companyCode;
  final Map<String, dynamic> address;
  final String subscriptionPlan;
  final DateTime createdAt;

  Company({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.slug,
    this.description,
    this.logoUrl,
    this.businessEmail,
    required this.companyCode,
    required this.address,
    required this.subscriptionPlan,
    required this.createdAt,
  });

  /// factory .empty() for initializing state or forms
  factory Company.empty() {
    return Company(
      id: '',
      ownerId: '',
      name: '',
      slug: '',
      description: null,
      logoUrl: null,
      businessEmail: null,
      companyCode: '',
      address: {},
      subscriptionPlan: SubscriptionPlan.free.value,
      createdAt: DateTime.now(),
    );
  }

  /// Convert Supabase JSON Map to Dart Object
  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'] ?? '',
      ownerId: json['owner_id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      logoUrl: json['logo_url'],
      businessEmail: json['business_email'],
      companyCode: json['company_code'] ?? '',
      address: json['address'] as Map<String, dynamic>? ?? {},
      subscriptionPlan: json['subscription_plan'] ?? 'free',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  /// Convert to JSON for Supabase Inserts/Updates
  Map<String, dynamic> toJson() {
    return {
      'id': id.isEmpty ? null : id, // Let Postgres generate UUID if empty
      'owner_id': ownerId,
      'name': name,
      'slug': slug,
      'description': description,
      'logo_url': logoUrl,
      'business_email': businessEmail,
      'company_code': companyCode,
      'address': address,
      'subscription_plan': subscriptionPlan,
    };
  }

  /// Returns a copy of the company with updated fields
  Company copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? slug,
    String? description,
    String? logoUrl,
    String? businessEmail,
    String? companyCode,
    Map<String, dynamic>? address,
    String? subscriptionPlan,
    DateTime? createdAt,
  }) {
    return Company(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      logoUrl: logoUrl ?? this.logoUrl,
      businessEmail: businessEmail ?? this.businessEmail,
      companyCode: companyCode ?? this.companyCode,
      address: address ?? this.address,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
