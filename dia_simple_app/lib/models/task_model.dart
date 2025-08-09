class Task {
  final int id;
  final String description;
  final int? assignedToEmployeeId;
  final DateTime dueDate;
  final String? status;
  final String? priority;

  Task({
    required this.id,
    required this.description,
    this.assignedToEmployeeId,
    required this.dueDate,
    this.status,
    this.priority,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      description: json['description'],
      assignedToEmployeeId: json['assigned_to_employee_id'],
      dueDate: DateTime.parse(json['due_date']),
      status: json['status'],
      priority: json['priority'],
    );
  }
}
