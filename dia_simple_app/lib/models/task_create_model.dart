class TaskCreate {
  final String description;
  final int? assignedToEmployeeId;
  final DateTime dueDate;
  final String? status;
  final String? priority;

  TaskCreate({
    required this.description,
    this.assignedToEmployeeId,
    required this.dueDate,
    this.status,
    this.priority,
  });

  Map<String, dynamic> toJson() => {
        'description': description,
        'assigned_to_employee_id': assignedToEmployeeId,
        'due_date': dueDate.toIso8601String().split('T').first, // Formato YYYY-MM-DD
        'status': status,
        'priority': priority,
      };
}
