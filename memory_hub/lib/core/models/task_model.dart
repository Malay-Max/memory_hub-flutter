import 'package:flutter/material.dart';

enum RecurrenceType { daily, weekly, monthly, custom }

class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final RecurrenceType recurrenceType;
  final int recurrenceInterval;
  final List<int>? recurrenceDays; // 0=Sun...6=Sat
  final DateTime startDate;
  final TimeOfDay? timeOfDay;
  final int notifyBeforeMin;
  final bool isActive;
  final bool isDeleted;
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.recurrenceType,
    this.recurrenceInterval = 1,
    this.recurrenceDays,
    required this.startDate,
    this.timeOfDay,
    this.notifyBeforeMin = 0,
    this.isActive = true,
    this.isDeleted = false,
    required this.createdAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    TimeOfDay? parsedTime;
    if (json['time_of_day'] != null) {
      final parts = (json['time_of_day'] as String).split(':');
      if (parts.length >= 2) {
        parsedTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    }

    return TaskModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      recurrenceType: RecurrenceType.values.firstWhere(
        (e) => e.toString().split('.').last == json['recurrence_type'],
        orElse: () => RecurrenceType.daily,
      ),
      recurrenceInterval: json['recurrence_interval'] as int? ?? 1,
      recurrenceDays: json['recurrence_days'] != null
          ? List<int>.from(json['recurrence_days'])
          : null,
      startDate: DateTime.parse(json['start_date'] as String),
      timeOfDay: parsedTime,
      notifyBeforeMin: json['notify_before_min'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    String? timeStr;
    if (timeOfDay != null) {
      timeStr =
          '${timeOfDay!.hour.toString().padLeft(2, '0')}:${timeOfDay!.minute.toString().padLeft(2, '0')}:00';
    }

    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'title': title,
      if (description != null) 'description': description,
      'recurrence_type': recurrenceType.toString().split('.').last,
      'recurrence_interval': recurrenceInterval,
      if (recurrenceDays != null) 'recurrence_days': recurrenceDays,
      'start_date':
          "${startDate.year.toString().padLeft(4, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day.toString().padLeft(2, '0')}",
      if (timeStr != null) 'time_of_day': timeStr,
      'notify_before_min': notifyBeforeMin,
      'is_active': isActive,
      'is_deleted': isDeleted,
    };
  }
}
