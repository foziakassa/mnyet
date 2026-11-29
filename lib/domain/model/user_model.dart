class UserModel {
  const UserModel({
    required this.fullName,
    required this.phone,
    this.password = '',
    this.role = 'buyer',
    this.id,
    this.isActive,
    this.createdAt,
    this.email,
  });

  final String? id;
  final String fullName;
  final String phone;
  final String password;
  final String role;
  final bool? isActive;
  final DateTime? createdAt;
  final String? email;

  bool get isBuyer => role.toLowerCase() == 'buyer';
  bool get isSeller => role.toLowerCase() == 'seller' || role.toLowerCase() == 'marketer';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String?,
      fullName: json['fullName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      password: json['password'] as String? ?? '',
      role: json['role'] as String? ?? 'buyer',
      isActive: json['isActive'] as bool?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      email: json['email'] as String?,
    );
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'fullName': fullName,
      'phone': phone,
      'password': password,
      'role': isSeller ? 'seller' : 'buyer',
    };
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'fullName': fullName,
      'phone': phone,
      'role': role,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (email != null) 'email': email,
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? phone,
    String? password,
    String? role,
    bool? isActive,
    DateTime? createdAt,
    String? email,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      email: email ?? this.email,
    );
  }
}
