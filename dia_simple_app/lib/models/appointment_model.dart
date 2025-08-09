class Appointment {
  final int id;
  final String title;
  final String date;
  final String? description;
  final int ownerId;

  Appointment({
    required this.id,
    required this.title,
    required this.date,
    this.description,
    required this.ownerId,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      title: json['title'],
      date: json['date'],
      description: json['description'],
      ownerId: json['owner_id'],
    );
  }
}
