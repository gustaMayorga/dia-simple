import 'dart:convert';

class ClientCreate {
  final String name;
  final String email;
  final String phone;
  final String? notes;
  final DateTime? lastContactDate;
  final double? totalRevenue;

  ClientCreate({
    required this.name,
    required this.email,
    required this.phone,
    this.notes,
    this.lastContactDate,
    this.totalRevenue,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'notes': notes,
        'last_contact_date': lastContactDate?.toIso8601String().split('T').first,
        'total_revenue': totalRevenue,
      };
}
