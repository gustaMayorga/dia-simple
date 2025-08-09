import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(expense.description ?? 'Expense Detail'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ${expense.amount}'),
            Text('Date: ${expense.date}'),
            Text('Due Date: ${expense.dueDate}'),
            Text('Status: ${expense.status}'),
          ],
        ),
      ),
    );
  }
}
