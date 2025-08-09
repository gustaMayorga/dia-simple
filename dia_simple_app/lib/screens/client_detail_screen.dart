import 'package:flutter/material.dart';
import '../models/client.dart';
import '../services/client_service.dart';
import '../models/client_history.dart';

class ClientDetailScreen extends StatefulWidget {
  final Client client;

  const ClientDetailScreen({super.key, required this.client});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  late Future<ClientHistory> futureClientHistory;
  final ClientService _clientService = ClientService();

  @override
  void initState() {
    super.initState();
    futureClientHistory = _clientService.getClientHistory(widget.client.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.client.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${widget.client.email}'),
            Text('Phone: ${widget.client.phone}'),
            const SizedBox(height: 20),
            const Text('History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Expanded(
              child: FutureBuilder<ClientHistory>(
                future: futureClientHistory,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData || snapshot.data!.events.isEmpty) {
                    return const Center(child: Text('No history found.'));
                  } else {
                    return ListView.builder(
                      itemCount: snapshot.data!.events.length,
                      itemBuilder: (context, index) {
                        final event = snapshot.data!.events[index];
                        return ListTile(
                          title: Text(event.title),
                          subtitle: Text(event.date),
                          leading: Icon(_getIconForEventType(event.eventType)),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForEventType(String eventType) {
    switch (eventType) {
      case 'appointment':
        return Icons.calendar_today;
      case 'task':
        return Icons.check_circle_outline;
      case 'income':
        return Icons.arrow_downward;
      case 'expense':
        return Icons.arrow_upward;
      default:
        return Icons.history;
    }
  }
}