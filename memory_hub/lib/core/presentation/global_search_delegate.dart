import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:memory_hub/features/events/providers/event_provider.dart';
import 'package:memory_hub/features/memories/providers/memory_provider.dart';
import 'package:memory_hub/features/tasks/providers/task_provider.dart';

class GlobalSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  GlobalSearchDelegate(this.ref)
    : super(searchFieldLabel: 'Search notes, events, tasks...');

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1E252B),
        elevation: 0,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('Type to start searching'));
    }
    return _buildSearchResults(context);
  }

  Widget _buildSearchResults(BuildContext context) {
    final lowerQuery = query.toLowerCase();

    // Fetch data from providers synchronously if available
    final memories = ref.read(memoriesProvider).value ?? [];
    final events = ref.read(eventsProvider).value ?? [];
    final tasks = ref.read(tasksProvider).value ?? [];

    final matchedMemories = memories
        .where((m) => m.content.toLowerCase().contains(lowerQuery))
        .toList();
    final matchedEvents = events
        .where(
          (e) =>
              e.title.toLowerCase().contains(lowerQuery) ||
              (e.description?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .toList();
    final matchedTasks = tasks
        .where(
          (t) =>
              t.title.toLowerCase().contains(lowerQuery) ||
              (t.description?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .toList();

    final totalMatches =
        matchedMemories.length + matchedEvents.length + matchedTasks.length;

    if (totalMatches == 0) {
      return const Center(child: Text('No matches found.'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (matchedMemories.isNotEmpty) ...[
          const Text(
            'Notes',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedMemories.map(
            (m) => ListTile(
              leading: const Icon(Icons.note),
              title: Text(m.content.split('\n').first),
              subtitle: Text(
                m.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const Divider(),
        ],
        if (matchedEvents.isNotEmpty) ...[
          const Text(
            'Events',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedEvents.map(
            (e) => ListTile(
              leading: const Icon(Icons.event),
              title: Text(e.title),
              subtitle: Text(DateFormat('MMM d').format(e.eventDate)),
            ),
          ),
          const Divider(),
        ],
        if (matchedTasks.isNotEmpty) ...[
          const Text(
            'Tasks',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedTasks.map(
            (t) => ListTile(
              leading: const Icon(Icons.task_alt),
              title: Text(t.title),
              subtitle: Text(t.recurrenceType.toString().split('.').last),
            ),
          ),
        ],
      ],
    );
  }
}
