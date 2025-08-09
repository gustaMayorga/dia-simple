class User {
  final int id;
  final String email;
  final bool isActive;
  final int roleId;

  User({
    required this.id,
    required this.email,
    required this.isActive,
    required this.roleId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      isActive: json['is_active'],
      roleId: json['role_id'],
    );
  }
}
