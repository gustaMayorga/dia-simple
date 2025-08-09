import 'client_history_event.dart';

class ClientHistory {
  final List<ClientHistoryEvent> events;

  ClientHistory({required this.events});

  factory ClientHistory.fromJson(Map<String, dynamic> json) {
    var list = json['events'] as List;
    List<ClientHistoryEvent> eventsList = list.map((i) => ClientHistoryEvent.fromJson(i)).toList();
    return ClientHistory(events: eventsList);
  }
}
