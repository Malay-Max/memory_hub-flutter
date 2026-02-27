import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:memory_hub/features/events/providers/event_provider.dart';
import 'package:memory_hub/core/models/event_model.dart';

class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar & Events')),
      body: eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            return const Center(child: Text('No upcoming events.'));
          }

          final upcoming = events.where((e) => !e.isCompleted).toList();
          final completed = events.where((e) => e.isCompleted).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Upcoming',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...upcoming.map((e) => _buildEventCard(context, ref, e)),

              if (completed.isNotEmpty) ...[
                const SizedBox(height: 32),
                ExpansionTile(
                  title: const Text(
                    'Archive (Completed)',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54,
                    ),
                  ),
                  children: completed
                      .map((e) => _buildEventCard(context, ref, e))
                      .toList(),
                ),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    WidgetRef ref,
    EventModel event,
  ) {
    final dateFormat = DateFormat('MMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Opacity(
        opacity: event.isCompleted ? 0.5 : 1.0,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: Colors.blue, width: 4)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(
              event.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                decoration: event.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (event.description != null) ...[
                  const SizedBox(height: 4),
                  Text(event.description!),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Colors.blue),
                    const SizedBox(width: 4),
                    Text(
                      '${dateFormat.format(event.eventDate)} at ${timeFormat.format(event.eventDate)}',
                    ),
                  ],
                ),
              ],
            ),
            trailing: Checkbox(
              value: event.isCompleted,
              onChanged: (val) {
                if (val == true && !event.isCompleted) {
                  ref.read(eventControllerProvider).markCompleted(event);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}
