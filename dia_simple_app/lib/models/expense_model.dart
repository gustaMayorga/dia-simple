class Expense {
  final int id;
  final String description;
  final double amount;
  final DateTime date;
  final String? category;

  Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    this.category,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      description: json['description'],
      amount: json['amount'].toDouble(),
      date: DateTime.parse(json['date']),
      category: json['category'],
    );
  }
}
