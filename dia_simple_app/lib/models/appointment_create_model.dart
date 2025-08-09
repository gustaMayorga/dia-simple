class AppointmentCreateModel {
  final String title;
  final String date;
  final String? description;

  AppointmentCreateModel({
    required this.title,
    required this.date,
    this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'date': date,
      'description': description,
    };
  }
}
