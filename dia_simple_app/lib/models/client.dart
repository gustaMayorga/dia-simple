class Client {
  final int id;
  final String name;
  final String email;
  final String phone;
  final String? notes;
  final DateTime? lastContactDate;
  final double? totalRevenue;

  Client({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.notes,
    this.lastContactDate,
    this.totalRevenue,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      notes: json['notes'],
      lastContactDate: json['last_contact_date'] != null
          ? DateTime.parse(json['last_contact_date'])
          : null,
      totalRevenue: json['total_revenue']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'notes': notes,
      'last_contact_date': lastContactDate?.toIso8601String().split('T').first,
      'total_revenue': totalRevenue,
    };
  }
}
