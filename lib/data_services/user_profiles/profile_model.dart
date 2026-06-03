class UserProfile {
  final String id;
  final String email;
  final String? fullName;
  final String role;
  final String? companyId;
  final String? avatarUrl;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.email,
    this.fullName,
    required this.role,
    required this.companyId,
    this.avatarUrl,
    required this.updatedAt,
  });

  /// Creates a blank/new profile instance with default values.
  /// Useful for initializing state or form controllers.
  factory UserProfile.empty() {
    return UserProfile(
      id: '',
      email: '',
      fullName: '',
      role: 'UNAUTHORIZED',
      companyId: null,
      avatarUrl: null,
      updatedAt: DateTime.now(),
    );
  }

  /// Convert Supabase JSON Map to Dart Object
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['full_name'],
      role: json['role'] ?? 'none',
      companyId: json['company_id'] ?? '',
      avatarUrl: json['avatar_url'],
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }

  /// Convert to JSON for full row inserts
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'company_id': companyId,
      'avatar_url': avatarUrl,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Immutable update method
  UserProfile copyWith({
    String? id,
    String? email,
    String? fullName,
    String? role,
    String? companyId,
    String? avatarUrl,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      companyId: companyId ?? this.companyId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
