import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/alert.dart';
import '../models/task.dart';
import '../models/income.dart';
import '../models/expense.dart';

import '../services/alert_service.dart';
import '../services/task_service.dart';
import '../services/finance_service.dart';

import 'edit_task_screen.dart';
import 'edit_income_screen.dart';
import 'edit_expense_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  late Future<List<Alert>> _futureAlerts;

  @override
  void initState() {
    super.initState();
    _futureAlerts = AlertService().getAlerts();
  }

  IconData _getIconForType(String eventType) {
    switch (eventType) {
      case 'task':
        return Icons.task_alt;
      case 'income':
        return Icons.attach_money;
      case 'expense':
        return Icons.money_off;
      default:
        return Icons.warning_amber_rounded;
    }
  }

  Future<void> _navigateToItem(BuildContext context, Alert alert) async {
    try {
      switch (alert.eventType) {
        case 'task':
          if (alert.eventId != null) {
            final Task task = await TaskService().getTask(alert.eventId!);
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditTaskScreen(task: task)),
              );
            }
          }
          break;
        case 'income':
          if (alert.eventId != null) {
            final Income income = await FinanceService().getIncome(alert.eventId!);
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditIncomeScreen(income: income, userId: alert.userId)),
              );
            }
          }
          break;
        case 'expense':
          if (alert.eventId != null) {
            final Expense expense = await FinanceService().getExpense(alert.eventId!);
            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => EditExpenseScreen(expense: expense, userId: alert.userId)),
              );
            }
          }
          break;
      }
    } catch (e) {
      print("Could not fetch item for alert: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo cargar el detalle del elemento.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
      ),
      body: FutureBuilder<List<Alert>>(
        future: _futureAlerts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No tienes alertas pendientes.'));
          } else {
            final alerts = snapshot.data!;
            return ListView.builder(
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    leading: Icon(_getIconForType(alert.eventType), color: Theme.of(context).colorScheme.primary),
                    title: Text(alert.title),
                    subtitle: Text('Vence: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(alert.dueDate))}'),
                    onTap: () => _navigateToItem(context, alert),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
