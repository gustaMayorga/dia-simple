import 'package:flutter/material.dart';
import '../models/income.dart';

class IncomeDetailScreen extends StatelessWidget {
  final Income income;

  const IncomeDetailScreen({super.key, required this.income});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(income.description ?? 'Income Detail'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Amount: ${income.amount}'),
            Text('Date: ${income.date}'),
            Text('Due Date: ${income.dueDate}'),
            Text('Status: ${income.status}'),
          ],
        ),
      ),
    );
  }
}
