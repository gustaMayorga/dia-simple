class UserCreate {
  final String email;
  final String password;
  final bool? isActive; // Make it nullable
  final int? roleId;   // Make it nullable

  UserCreate({
    required this.email,
    required this.password,
    this.isActive, // No longer required
    this.roleId,   // No longer required
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'email': email,
      'password': password,
    };
    if (isActive != null) {
      data['is_active'] = isActive;
    }
    if (roleId != null) {
      data['role_id'] = roleId;
    }
    return data;
  }
}
