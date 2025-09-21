class UserModel {
  final String id;
  final String fullName;
  final String? businessName;
  final String email;
  final String phone;
  final String role;
  final String? profileImage;
  final String? businessType;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  UserModel({
    required this.id,
    required this.fullName,
    this.businessName,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImage,
    this.businessType,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      fullName: json['fullName'] ?? json['name'] ?? '',
      businessName: json['businessName'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? json['roleId']?.toString() ?? '',
      profileImage: json['profileImage'],
      businessType: json['businessType'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.tryParse(json['lastLoginAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'businessName': businessName,
      'email': email,
      'phone': phone,
      'role': role,
      'profileImage': profileImage,
      'businessType': businessType,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
    };
  }

  UserModel copyWith({
    String? id,
    String? fullName,
    String? businessName,
    String? email,
    String? phone,
    String? role,
    String? profileImage,
    String? businessType,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      businessName: businessName ?? this.businessName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      businessType: businessType ?? this.businessType,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
    );
  }
} 