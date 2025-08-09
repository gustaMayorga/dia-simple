class Client {
  final int id;
  final String name;
  final String? contactPerson;
  final String email;
  final String? phone;
  final String? address;
  final String? notes;
  final DateTime? lastContactDate;
  final double? totalRevenue;

  Client({
    required this.id,
    required this.name,
    this.contactPerson,
    required this.email,
    this.phone,
    this.address,
    this.notes,
    this.lastContactDate,
    this.totalRevenue,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      name: json['name'],
      contactPerson: json['contact_person'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      notes: json['notes'],
      lastContactDate: json['last_contact_date'] != null ? DateTime.parse(json['last_contact_date']) : null,
      totalRevenue: json['total_revenue']?.toDouble(),
    );
  }
}
