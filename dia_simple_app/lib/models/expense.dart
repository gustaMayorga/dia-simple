import 'category.dart';
import 'client.dart';

class Expense {
  final int id;
  final double amount;
  final String? description;
  final String date;
  final String? dueDate;
  final String? status;
  final int userId;
  final int? clientId;
  final Category? category;
  final Client? client;

  Expense({
    required this.id,
    required this.amount,
    this.description,
    required this.date,
    this.dueDate,
    this.status,
    required this.userId,
    this.clientId,
    this.category,
    this.client,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      amount: json['amount'].toDouble(),
      description: json['description'],
      date: json['date'],
      dueDate: json['due_date'],
      status: json['status'],
      userId: json['user_id'],
      clientId: json['client_id'],
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      client: json['client'] != null ? Client.fromJson(json['client']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'date': date,
      'due_date': dueDate,
      'status': status,
      'user_id': userId,
      'category_id': category?.id, // Enviamos solo el ID de la categoría
      'client_id': clientId,
    };
  }
}
