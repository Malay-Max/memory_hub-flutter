import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/core/models/task_model.dart';
import 'package:memory_hub/core/services/database_service.dart';
import 'package:memory_hub/core/services/notification_service.dart';

final tasksProvider = FutureProvider<List<TaskModel>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return dbService.getTasks();
});

final taskControllerProvider = Provider<TaskController>((ref) {
  return TaskController(ref);
});

class TaskController {
  final Ref _ref;

  TaskController(this._ref);

  DatabaseService get _db => _ref.read(databaseServiceProvider);
  NotificationService get _notifications =>
      _ref.read(notificationServiceProvider);

  Future<void> createTask({
    required String title,
    String? description,
    required RecurrenceType recurrenceType,
    int recurrenceInterval = 1,
    required DateTime startDate,
    TimeOfDay? timeOfDay,
    List<int>? recurrenceDays,
    int notifyBeforeMin = 0,
  }) async {
    final newTask = TaskModel(
      id: '',
      userId: '',
      title: title,
      description: description,
      recurrenceType: recurrenceType,
      recurrenceInterval: recurrenceInterval,
      recurrenceDays: recurrenceDays,
      startDate: startDate,
      timeOfDay: timeOfDay,
      notifyBeforeMin: notifyBeforeMin,
      createdAt: DateTime.now(),
    );

    await _db.createTask(newTask);
    _ref.invalidate(tasksProvider);

    // Schedule initial local notification if time is set
    if (timeOfDay != null) {
      DateTime nextOccurrence = DateTime(
        startDate.year,
        startDate.month,
        startDate.day,
        timeOfDay.hour,
        timeOfDay.minute,
      );
      if (nextOccurrence.isBefore(DateTime.now())) {
        nextOccurrence = nextOccurrence.add(
          const Duration(days: 1),
        ); // Simplified for daily
      }
      final notifyTime = nextOccurrence.subtract(
        Duration(minutes: notifyBeforeMin),
      );

      await _notifications.scheduleEventNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: 'Task Due: $title',
        body: description ?? 'Time for your task!',
        scheduledDate: notifyTime,
      );
    }
  }

  Future<void> toggleActive(TaskModel task) async {
    final updated = TaskModel(
      id: task.id,
      userId: task.userId,
      title: task.title,
      description: task.description,
      recurrenceType: task.recurrenceType,
      recurrenceInterval: task.recurrenceInterval,
      recurrenceDays: task.recurrenceDays,
      startDate: task.startDate,
      timeOfDay: task.timeOfDay,
      notifyBeforeMin: task.notifyBeforeMin,
      isActive: !task.isActive,
      isDeleted: task.isDeleted,
      createdAt: task.createdAt,
    );
    await _db.updateTask(updated);
    _ref.invalidate(tasksProvider);
  }

  Future<void> deleteTask(String id) async {
    await _db.softDeleteTask(id);
    _ref.invalidate(tasksProvider);
  }
}
