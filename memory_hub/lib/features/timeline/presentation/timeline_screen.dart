import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:memory_hub/features/events/providers/event_provider.dart';
import 'package:memory_hub/features/tasks/providers/task_provider.dart';

class TimelineScreen extends ConsumerWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);
    final tasksAsync = ref.watch(tasksProvider);

    if (eventsAsync.isLoading || tasksAsync.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (eventsAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Timeline')),
        body: Center(child: Text('Error loading events: ${eventsAsync.error}')),
      );
    }

    if (tasksAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: const Text('Timeline')),
        body: Center(child: Text('Error loading tasks: ${tasksAsync.error}')),
      );
    }

    final events = eventsAsync.value ?? [];
    final tasks = tasksAsync.value ?? [];

    // Filter to only upcoming/active
    final upcomingEvents = events.where((e) => !e.isCompleted).toList();
    final activeTasks = tasks.where((t) => t.isActive).toList();

    // Create a unified list of timeline items
    final timelineItems = <_TimelineItem>[];

    final now = DateTime.now();
    for (final e in upcomingEvents) {
      timelineItems.add(
        _TimelineItem(
          title: e.title,
          description: e.description,
          date: e.eventDate,
          type: 'Event',
          color: Colors.blue,
          icon: Icons.event,
          timeOfDay: TimeOfDay.fromDateTime(e.eventDate),
          sortDate: e.eventDate,
        ),
      );
    }

    for (final t in activeTasks) {
      DateTime sortDate = t.startDate;
      if (t.timeOfDay != null) {
        DateTime taskDT = DateTime(
          now.year,
          now.month,
          now.day,
          t.timeOfDay!.hour,
          t.timeOfDay!.minute,
        );
        if (taskDT.isBefore(now)) {
          taskDT = taskDT.add(const Duration(days: 1));
        }
        sortDate = taskDT;
      } else {
        sortDate = DateTime(now.year, now.month, now.day);
      }

      timelineItems.add(
        _TimelineItem(
          title: t.title,
          description: t.description,
          date: sortDate,
          type: 'Task',
          color: Colors.purple,
          icon: Icons.task_alt,
          timeOfDay: t.timeOfDay,
          sortDate: sortDate,
        ),
      );
    }

    // Sort chronologically by the absolute sortDate
    timelineItems.sort((a, b) => a.sortDate.compareTo(b.sortDate));

    return Scaffold(
      appBar: AppBar(title: const Text('Upcoming Timeline')),
      body: timelineItems.isEmpty
          ? const Center(child: Text('No upcoming tasks or events.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: timelineItems.length,
              itemBuilder: (context, index) {
                final item = timelineItems[index];
                final dateFormat = DateFormat('MMM d, yyyy');

                String timeString = '';
                if (item.timeOfDay != null) {
                  final dt = DateTime(
                    2020,
                    1,
                    1,
                    item.timeOfDay!.hour,
                    item.timeOfDay!.minute,
                  );
                  timeString = DateFormat('h:mm a').format(dt);
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: item.color, width: 4),
                      ),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: item.color.withOpacity(0.2),
                        child: Icon(item.icon, color: item.color),
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (item.description != null &&
                              item.description!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.description!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                dateFormat.format(item.date),
                                style: const TextStyle(color: Colors.white70),
                              ),
                              if (timeString.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.white54,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  timeString,
                                  style: const TextStyle(color: Colors.white54),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      trailing: Chip(
                        label: Text(
                          item.type,
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: item.color.withOpacity(0.1),
                        side: BorderSide.none,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _TimelineItem {
  final String title;
  final String? description;
  final DateTime date;
  final String type;
  final Color color;
  final IconData icon;
  final TimeOfDay? timeOfDay;
  final DateTime sortDate;

  _TimelineItem({
    required this.title,
    this.description,
    required this.date,
    required this.type,
    required this.color,
    required this.icon,
    this.timeOfDay,
    required this.sortDate,
  });
}
