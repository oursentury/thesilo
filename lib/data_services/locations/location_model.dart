class Location {
  final String id;
  final String companyId;
  final String? managerId; // The assigned user's ID
  final String name;
  final String? locationType;
  final Map<String, dynamic> address;
  final Map<String, dynamic> hoursOfOperation;
  final bool isActive;
  final String? dba;
  final DateTime createdAt;

  Location({
    required this.id,
    required this.companyId,
    this.managerId,
    required this.name,
    this.locationType,
    required this.address,
    required this.hoursOfOperation,
    required this.isActive,
    this.dba,
    required this.createdAt,
  });

  factory Location.empty() {
    return Location(
      id: '',
      companyId: '',
      managerId: null,
      name: '',
      locationType: 'Branch',
      address: {},
      hoursOfOperation: {},
      isActive: true,
      dba: null,
      createdAt: DateTime.now(),
    );
  }

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      managerId: json['manager_id'],
      name: json['name'] ?? '',
      locationType: json['location_type'],
      address: json['address'] as Map<String, dynamic>? ?? {},
      hoursOfOperation: json['hours_of_operation'] as Map<String, dynamic>? ?? {},
      isActive: json['is_active'] ?? true,
      dba: json['dba'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'company_id': companyId,
      'manager_id': managerId, // Can be null if no user is assigned
      'name': name,
      'location_type': locationType,
      'address': address,
      'hours_of_operation': hoursOfOperation,
      'is_active': isActive,
      'dba': dba,
    };
  }

  Location copyWith({
    String? id,
    String? companyId,
    String? managerId,
    String? name,
    String? locationType,
    Map<String, dynamic>? address,
    Map<String, dynamic>? hoursOfOperation,
    bool? isActive,
    String? dba,
    DateTime? createdAt,
  }) {
    return Location(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      managerId: managerId ?? this.managerId,
      name: name ?? this.name,
      locationType: locationType ?? this.locationType,
      address: address ?? this.address,
      hoursOfOperation: hoursOfOperation ?? this.hoursOfOperation,
      isActive: isActive ?? this.isActive,
      dba: dba ?? this.dba,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
