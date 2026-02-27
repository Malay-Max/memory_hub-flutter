import 'package:flutter/material.dart';
import 'package:memory_hub/features/memories/presentation/create_memory_sheet.dart';
import 'package:memory_hub/features/events/presentation/create_event_sheet.dart';
import 'package:memory_hub/features/tasks/presentation/create_task_sheet.dart';

class ActionSelectionSheet extends StatelessWidget {
  const ActionSelectionSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const ActionSelectionSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 48),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 32),
          _buildActionButton(
            context,
            icon: Icons.edit_note,
            title: 'Quick Note',
            subtitle: 'Unload your thoughts...',
            iconColor: Colors.orange,
            onTap: () {
              Navigator.pop(context); // Close the action selection
              CreateMemorySheet.show(context); // Open the note creation sheet
            },
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            context,
            icon: Icons.calendar_today,
            title: 'Reminder',
            subtitle: 'Don\'t forget a specific event',
            iconColor: Colors.blue,
            onTap: () {
              Navigator.pop(context);
              CreateEventSheet.show(context);
            },
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            context,
            icon: Icons.repeat,
            title: 'Recurring Task',
            subtitle: 'Habits and chores',
            iconColor: Colors.purple,
            onTap: () {
              Navigator.pop(context);
              CreateTaskSheet.show(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
