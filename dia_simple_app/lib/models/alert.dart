class Alert {
  final int? id;
  final String title;
  final String? description;
  final String dueDate;
  final bool isRead;
  final int userId;
  final int? clientId;
  final String eventType;
  final int? eventId;

  Alert({
    this.id,
    required this.title,
    this.description,
    required this.dueDate,
    required this.isRead,
    required this.userId,
    this.clientId,
    required this.eventType,
    this.eventId,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Sin título',
      description: json['description'],
      dueDate: json['due_date'] ?? DateTime.now().toString(),
      isRead: json['is_read'] ?? false,
      userId: json['user_id'] ?? 0,
      clientId: json['client_id'],
      eventType: json['event_type'] ?? 'unknown',
      eventId: json['event_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'due_date': dueDate,
      'is_read': isRead,
      'user_id': userId,
      'client_id': clientId,
      'event_type': eventType,
      'event_id': eventId,
    };
  }
}
