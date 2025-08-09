import 'client.dart';

class Appointment {
  final int id;
  final String title;
  final String date;
  final String? description;
  final int ownerId;
  final int? clientId;
  final Client? client;

  Appointment({
    required this.id,
    required this.title,
    required this.date,
    this.description,
    required this.ownerId,
    this.clientId,
    this.client,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      title: json['title'],
      date: json['date'],
      description: json['description'],
      ownerId: json['owner_id'],
      clientId: json['client_id'],
      client: json['client'] != null ? Client.fromJson(json['client']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date,
      'description': description,
      'owner_id': ownerId,
      'client_id': clientId,
    };
  }
}
