import 'client.dart';

class Task {
  final int id;
  final String title;
  final String description;
  final String dueDate;
  final bool isCompleted;
  final int? clientId;
  final Client? client;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.isCompleted,
    this.clientId,
    this.client,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      dueDate: json['due_date'],
      isCompleted: json['is_completed'],
      clientId: json['client_id'],
      client: json['client'] != null ? Client.fromJson(json['client']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'is_completed': isCompleted,
      'client_id': clientId,
    };
  }
}
