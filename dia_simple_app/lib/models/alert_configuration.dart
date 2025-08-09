import 'dart:convert';

class AlertConfiguration {
  final int id;
  final int userId;
  final String eventType;
  final int daysBeforeDue;
  final String? statusFilter;
  final bool isActive;

  AlertConfiguration({
    required this.id,
    required this.userId,
    required this.eventType,
    required this.daysBeforeDue,
    this.statusFilter,
    required this.isActive,
  });

  factory AlertConfiguration.fromJson(Map<String, dynamic> json) {
    return AlertConfiguration(
      id: json['id'],
      userId: json['user_id'],
      eventType: json['event_type'],
      daysBeforeDue: json['days_before_due'],
      statusFilter: json['status_filter'],
      isActive: json['is_active'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'event_type': eventType,
      'days_before_due': daysBeforeDue,
      'status_filter': statusFilter,
      'is_active': isActive,
    };
  }
}

class AlertConfigurationCreate {
  final String eventType;
  final int daysBeforeDue;
  final String? statusFilter;
  final bool isActive;

  AlertConfigurationCreate({
    required this.eventType,
    required this.daysBeforeDue,
    this.statusFilter,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'event_type': eventType,
      'days_before_due': daysBeforeDue,
      'status_filter': statusFilter,
      'is_active': isActive,
    };
  }
}
