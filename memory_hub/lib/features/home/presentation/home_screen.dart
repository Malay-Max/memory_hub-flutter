import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/core/models/memory_model.dart';
import 'package:memory_hub/features/auth/providers/auth_provider.dart';
import 'package:memory_hub/features/memories/providers/memory_provider.dart';
import 'package:memory_hub/features/memories/presentation/create_memory_sheet.dart';
import 'package:memory_hub/features/events/providers/event_provider.dart';
import 'package:memory_hub/features/tasks/providers/task_provider.dart';
import 'package:memory_hub/core/presentation/global_search_delegate.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _filter = 'All'; // 'All', 'Pinned', 'Recent'
  String? _selectedTagFilter;

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning,';
    } else if (hour < 17) {
      return 'Good afternoon,';
    } else {
      return 'Good evening,';
    }
  }

  @override
  Widget build(BuildContext context) {
    final memoriesAsync = ref.watch(memoriesProvider);
    final eventsAsync = ref.watch(eventsProvider);
    final tasksAsync = ref.watch(tasksProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    (user?.userMetadata?['display_name'] ?? 'A')[0]
                        .toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getGreeting(),
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                    Text(
                      user?.userMetadata?['display_name'] ?? 'Alex',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: GlobalSearchDelegate(ref));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider).signOut();
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Next 24 Hours Section (Placeholder bridging Events/Tasks)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'Next 24 Hours',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Chip(
                            label: Text(
                              'URGENT',
                              style: TextStyle(fontSize: 10),
                            ),
                            backgroundColor: Color(0xFF1B3D4A),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: () {
                          context.go('/home/timeline');
                        },
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildNext24HoursScope(eventsAsync, tasksAsync),
                ],
              ),
            ),
          ),

          // Quick Notes Section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Quick Notes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (_selectedTagFilter != null) ...[
                              InputChip(
                                label: Text('#$_selectedTagFilter'),
                                onDeleted: () {
                                  setState(() => _selectedTagFilter = null);
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _filter == 'All',
                              onSelected: (_) =>
                                  setState(() => _filter = 'All'),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Pinned'),
                              selected: _filter == 'Pinned',
                              onSelected: (_) =>
                                  setState(() => _filter = 'Pinned'),
                            ),
                            const SizedBox(width: 8),
                            ChoiceChip(
                              label: const Text('Recent'),
                              selected: _filter == 'Recent',
                              onSelected: (_) =>
                                  setState(() => _filter = 'Recent'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Memories Grid
          memoriesAsync.when(
            data: (memories) {
              // Apply filters
              var filteredMemories = memories.where((m) {
                if (_filter == 'Pinned' && !m.isPinned) return false;
                if (_selectedTagFilter != null &&
                    !m.tags.contains(_selectedTagFilter)) {
                  return false;
                }
                return true;
              }).toList();

              if (_filter == 'Recent') {
                // Already sorted by created_at descending in provider
              }

              if (filteredMemories.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(child: Text('No notes match your filters.')),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildMemoryCard(context, filteredMemories[index]);
                  }, childCount: filteredMemories.length),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, st) => SliverFillRemaining(
              child: Center(child: Text('Error loading memories: $e')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNext24HoursScope(AsyncValue eventsAsync, AsyncValue tasksAsync) {
    if (eventsAsync.isLoading || tasksAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final events = eventsAsync.value ?? [];
    final tasks = tasksAsync.value ?? [];

    final now = DateTime.now();
    final next24h = now.add(const Duration(hours: 24));

    final upcomingItems = <Map<String, dynamic>>[];

    for (final e in events) {
      if (!e.isCompleted &&
          e.eventDate.isAfter(now) &&
          e.eventDate.isBefore(next24h)) {
        upcomingItems.add({
          'time': TimeOfDay.fromDateTime(e.eventDate),
          'title': e.title,
          'subtitle': e.description ?? 'One-time event',
          'color': Colors.blue,
          'originalTime': e.eventDate,
        });
      }
    }

    for (final t in tasks) {
      if (t.isActive && t.timeOfDay != null) {
        // Simplified next occurrence logic for recurring tasks today/tomorrow
        var taskDT = DateTime(
          now.year,
          now.month,
          now.day,
          t.timeOfDay!.hour,
          t.timeOfDay!.minute,
        );
        if (taskDT.isBefore(now)) {
          taskDT = taskDT.add(const Duration(days: 1));
        }
        if (taskDT.isBefore(next24h)) {
          upcomingItems.add({
            'time': t.timeOfDay!,
            'title': t.title,
            'subtitle': t.recurrenceType
                .toString()
                .split('.')
                .last
                .toUpperCase(),
            'color': Colors.purple,
            'originalTime': taskDT,
          });
        }
      }
    }

    upcomingItems.sort(
      (a, b) => (a['originalTime'] as DateTime).compareTo(
        b['originalTime'] as DateTime,
      ),
    );

    if (upcomingItems.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 16.0),
          child: Text(
            'No events or tasks in the next 24 hours.',
            style: TextStyle(color: Colors.white54),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: upcomingItems.map((item) {
          final timeStr =
              '${(item['time'] as TimeOfDay).hour.toString().padLeft(2, '0')}:${(item['time'] as TimeOfDay).minute.toString().padLeft(2, '0')}';
          return Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: _buildUpcomingCard(
              context,
              timeStr,
              item['title'],
              item['subtitle'],
              item['color'] as Color,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUpcomingCard(
    BuildContext context,
    String time,
    String title,
    String subtitle,
    Color accentColor,
  ) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
              const Icon(
                Icons.check_circle_outline,
                size: 20,
                color: Colors.white54,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 14, color: Colors.white54),
              const SizedBox(width: 4),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryCard(BuildContext context, MemoryModel memory) {
    final bool isShoppingList = memory.content.contains('\n-');
    final String timeAgo = _formatTimeAgo(memory.createdAt);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    memory.isPinned
                        ? Icons.push_pin
                        : (isShoppingList
                              ? Icons.format_list_bulleted
                              : Icons.lightbulb),
                    color: memory.isPinned
                        ? Colors.orange
                        : Theme.of(context).colorScheme.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeAgo,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                iconSize: 18,
                padding: EdgeInsets.zero,
                onSelected: (val) {
                  final ctrl = ref.read(memoryControllerProvider);
                  if (val == 'pin') {
                    ctrl.togglePin(memory);
                  } else if (val == 'delete') {
                    ctrl.deleteMemory(memory.id);
                  } else if (val == 'edit') {
                    CreateMemorySheet.show(context, existingMemory: memory);
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(memory.isPinned ? 'Unpin' : 'Pin'),
                  ),
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Archive',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            memory.content.split('\n').first, // Treat first line as title
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              memory.content,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              overflow: TextOverflow.fade,
            ),
          ),
          if (memory.tags.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: memory.tags.map((tag) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4.0, top: 4.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTagFilter = tag;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#$tag',
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
