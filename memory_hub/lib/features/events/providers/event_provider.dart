import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/core/models/event_model.dart';
import 'package:memory_hub/core/services/database_service.dart';
import 'package:memory_hub/core/services/notification_service.dart';

final eventsProvider = FutureProvider<List<EventModel>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return dbService.getEvents();
});

final eventControllerProvider = Provider<EventController>((ref) {
  return EventController(ref);
});

class EventController {
  final Ref _ref;

  EventController(this._ref);

  DatabaseService get _db => _ref.read(databaseServiceProvider);
  NotificationService get _notifications =>
      _ref.read(notificationServiceProvider);

  Future<void> createEvent({
    required String title,
    String? description,
    required DateTime eventDate,
    int notifyBeforeMin = 30,
  }) async {
    final newEvent = EventModel(
      id: '',
      userId: '',
      title: title,
      description: description,
      eventDate: eventDate,
      notifyBeforeMin: notifyBeforeMin,
      createdAt: DateTime.now(),
    );

    await _db.createEvent(newEvent);
    _ref.invalidate(eventsProvider);

    // Schedule local notification
    final notifyTime = eventDate.subtract(Duration(minutes: notifyBeforeMin));
    if (notifyTime.isAfter(DateTime.now())) {
      await _notifications.scheduleEventNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: 'Reminder: $title',
        body: description ?? 'You have an upcoming event.',
        scheduledDate: notifyTime,
      );
    }
  }

  Future<void> markCompleted(EventModel event) async {
    final updated = EventModel(
      id: event.id,
      userId: event.userId,
      title: event.title,
      description: event.description,
      eventDate: event.eventDate,
      notifyBeforeMin: event.notifyBeforeMin,
      isCompleted: true,
      isDeleted: event.isDeleted,
      createdAt: event.createdAt,
    );
    await _db.updateEvent(updated);
    _ref.invalidate(eventsProvider);
  }

  Future<void> deleteEvent(String id) async {
    await _db.softDeleteEvent(id);
    _ref.invalidate(eventsProvider);
  }
}
