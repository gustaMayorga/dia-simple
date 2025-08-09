class QuotationCreate {
  final int clientId;
  final DateTime date;
  final String description;
  final double amount;
  final String? status;

  QuotationCreate({
    required this.clientId,
    required this.date,
    required this.description,
    required this.amount,
    this.status,
  });

  Map<String, dynamic> toJson() => {
        'client_id': clientId,
        'date': date.toIso8601String().split('T').first, // Formato YYYY-MM-DD
        'description': description,
        'amount': amount,
        'status': status,
      };
}