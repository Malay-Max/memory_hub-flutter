import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/features/tasks/providers/task_provider.dart';
import 'package:memory_hub/core/models/task_model.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Recurring Tasks')),
      body: tasksAsync.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(child: Text('No recurring tasks.'));
          }

          final active = tasks.where((t) => t.isActive).toList();
          final inactive = tasks.where((t) => !t.isActive).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Active Habits',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...active.map((t) => _buildTaskCard(context, ref, t)),

              if (inactive.isNotEmpty) ...[
                const SizedBox(height: 32),
                ExpansionTile(
                  title: const Text(
                    'Archive (Paused)',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white54,
                    ),
                  ),
                  children: inactive
                      .map((t) => _buildTaskCard(context, ref, t))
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

  Widget _buildTaskCard(BuildContext context, WidgetRef ref, TaskModel task) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Opacity(
        opacity: task.isActive ? 1.0 : 0.5,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Colors.purple, width: 4)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.description != null) ...[
                  const SizedBox(height: 4),
                  Text(task.description!),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.repeat, size: 16, color: Colors.purple),
                    const SizedBox(width: 4),
                    Text(
                      task.recurrenceType
                          .toString()
                          .split('.')
                          .last
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Colors.purple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (task.timeOfDay != null) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.white54,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${task.timeOfDay!.hour.toString().padLeft(2, '0')}:${task.timeOfDay!.minute.toString().padLeft(2, '0')}',
                        style: const TextStyle(color: Colors.white54),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            trailing: Switch(
              value: task.isActive,
              onChanged: (val) {
                ref.read(taskControllerProvider).toggleActive(task);
              },
            ),
          ),
        ),
      ),
    );
  }
}
