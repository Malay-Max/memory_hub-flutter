import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/features/memories/providers/memory_provider.dart';

import 'package:memory_hub/core/models/memory_model.dart';

class CreateMemorySheet extends ConsumerStatefulWidget {
  final MemoryModel? existingMemory;

  const CreateMemorySheet({super.key, this.existingMemory});

  static void show(BuildContext context, {MemoryModel? existingMemory}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => CreateMemorySheet(existingMemory: existingMemory),
    );
  }

  @override
  ConsumerState<CreateMemorySheet> createState() => _CreateMemorySheetState();
}

class _CreateMemorySheetState extends ConsumerState<CreateMemorySheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final List<String> _selectedTags = [];
  bool _isSaving = false;

  final List<Map<String, dynamic>> _availableTags = [
    {'name': 'Ideas', 'color': Colors.blue},
    {'name': 'To-Buy', 'color': Colors.green},
    {'name': 'Reference', 'color': Colors.purple},
    {'name': 'Urgent', 'color': Colors.red},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty && desc.isEmpty) return;

    final combinedContent = title.isNotEmpty ? '$title\n$desc'.trim() : desc;

    setState(() => _isSaving = true);

    try {
      if (widget.existingMemory != null) {
        final updated = MemoryModel(
          id: widget.existingMemory!.id,
          userId: widget.existingMemory!.userId,
          content: combinedContent,
          tags: _selectedTags,
          isPinned: widget.existingMemory!.isPinned,
          isDeleted: widget.existingMemory!.isDeleted,
          createdAt: widget.existingMemory!.createdAt,
          updatedAt: DateTime.now(),
        );
        await ref.read(memoryControllerProvider).updateMemory(updated);
      } else {
        await ref
            .read(memoryControllerProvider)
            .createMemory(combinedContent, _selectedTags);
      }
      if (mounted) {
        Navigator.pop(context); // Close the sheet on success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save note: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _addCustomTag() async {
    final controller = TextEditingController();
    final tag = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Tag'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter tag name...'),
          onSubmitted: (val) => Navigator.pop(context, val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (tag != null && tag.isNotEmpty) {
      if (!_availableTags.any((t) => t['name'] == tag)) {
        setState(() {
          _availableTags.add({'name': tag, 'color': Colors.grey});
        });
      }
      if (!_selectedTags.contains(tag)) {
        _toggleTag(tag);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add padding to handle the keyboard pushing the sheet up
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.only(
        top: 24,
        left: 16,
        right: 16,
        bottom: bottomInset > 0 ? bottomInset + 16 : 48,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
              Text(
                widget.existingMemory != null ? 'Edit Note' : 'New Note',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _isSaving ? null : _saveNote,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'TODAY, ${TimeOfDay.now().format(context)}'.toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleController,
            autofocus: true,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: 'Title',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
          ),
          TextField(
            controller: _descController,
            maxLines: 4,
            minLines: 2,
            decoration: const InputDecoration(
              hintText: 'Unload your thoughts...',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          const Divider(color: Colors.white12),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ..._availableTags.map((tagObj) {
                  final tag = tagObj['name'] as String;
                  final color = tagObj['color'] as Color;
                  final isSelected = _selectedTags.contains(tag);

                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(tag),
                      selected: isSelected,
                      onSelected: (_) => _toggleTag(tag),
                      backgroundColor: Colors.transparent,
                      selectedColor: color.withOpacity(0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? color : Colors.white24,
                        ),
                      ),
                      avatar: isSelected
                          ? Icon(Icons.circle, size: 8, color: color)
                          : null,
                    ),
                  );
                }),
                ActionChip(
                  label: const Text('+ Custom Tag'),
                  onPressed: _addCustomTag,
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: const BorderSide(
                      color: Colors.white24,
                      style: BorderStyle.solid,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Icon buttons removed as requested
        ],
      ),
    );
  }
}
