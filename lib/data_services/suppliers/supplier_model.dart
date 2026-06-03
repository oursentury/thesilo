import 'package:uuid/uuid.dart';

class Supplier {
  final String? id;
  final String? companyId;
  final String name;
  final String? contactName;
  final String? email;
  final String? phone;
  final String? address;
  final String? category;

  Supplier({
    required this.id,
    required this.companyId,
    required this.name,
    this.contactName,
    this.email,
    this.phone,
    this.address,
    this.category,
  });

  // Empty state for "Add Supplier" form
  factory Supplier.empty() => Supplier(
    id: '',
    companyId: '',
    name: '',
    contactName: '',
    email: '',
    phone: '',
    address: '',
    category: 'General',
  );

  Supplier copyWith({
    String? id,
    String? companyId,
    String? name,
    String? contactName,
    String? email,
    String? phone,
    String? address,
    String? category,
  }) => Supplier(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    name: name ?? this.name,
    contactName: contactName ?? this.contactName,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    category: category ?? this.category,
  );

  factory Supplier.fromJson(Map<String, dynamic> json) => Supplier(
    id: json['id'],
    companyId: json['company_id'],
    name: json['name'],
    contactName: json['contact_name'],
    email: json['email'],
    phone: json['phone'],
    address: json['address'],
    category: json['category'],
  );

  Map<String, dynamic> toJson() => {
    'id': id ?? Uuid().v4(),
    'company_id': companyId,
    'name': name,
    'contact_name': contactName,
    'email': email,
    'phone': phone,
    'address': address,
    'category': category,
  };
}
