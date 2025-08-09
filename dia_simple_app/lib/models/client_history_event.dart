class ClientHistoryEvent {
  final String eventType;
  final int eventId;
  final String title;
  final String date;
  final String? description;

  ClientHistoryEvent({
    required this.eventType,
    required this.eventId,
    required this.title,
    required this.date,
    this.description,
  });

  factory ClientHistoryEvent.fromJson(Map<String, dynamic> json) {
    return ClientHistoryEvent(
      eventType: json['event_type'],
      eventId: json['event_id'],
      title: json['title'],
      date: json['date'],
      description: json['description'],
    );
  }
}
