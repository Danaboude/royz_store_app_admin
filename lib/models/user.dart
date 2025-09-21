class User {
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? profileImage;
  final int roleId;
  final String roleName;
  final bool isActive;
  final bool isVerified;

  User({
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    this.address,
    this.profileImage,
    required this.roleId,
    required this.roleName,
    required this.isActive,
    required this.isVerified,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      profileImage: json['profile_image'],
      roleId: json['role_id'] ?? 0,
      roleName: json['role_name'] ?? '',
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      isVerified: json['is_verified'] == 1 || json['is_verified'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'name': name,
    'email': email,
    'phone': phone,
    'address': address,
    'profile_image': profileImage,
    'role_id': roleId,
    'role_name': roleName,
    'is_active': isActive,
    'is_verified': isVerified,
  };
} 