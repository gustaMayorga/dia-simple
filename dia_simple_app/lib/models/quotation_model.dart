class Quotation {
  final int id;
  final int? clientId; // Ahora es nullable
  final DateTime date;
  final String description;
  final double amount;
  final String? status;

  Quotation({
    required this.id,
    this.clientId, // Ya no es required
    required this.date,
    required this.description,
    required this.amount,
    this.status,
  });

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      id: json['id'],
      clientId: json['client_id'], // Manejará null automáticamente
      date: DateTime.parse(json['date']),
      description: json['description'],
      amount: json['amount'].toDouble(),
      status: json['status'],
    );
  }
}