class ExpenseCreate {
  final String description;
  final double amount;
  final DateTime date;
  final String? category;

  ExpenseCreate({
    required this.description,
    required this.amount,
    required this.date,
    this.category,
  });

  Map<String, dynamic> toJson() => {
        'description': description,
        'amount': amount,
        'date': date.toIso8601String().split('T').first, // Formato YYYY-MM-DD
        'category': category,
      };
}
