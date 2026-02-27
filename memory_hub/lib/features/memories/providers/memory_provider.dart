import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memory_hub/core/models/memory_model.dart';
import 'package:memory_hub/core/services/database_service.dart';

// Provides the list of memories
final memoriesProvider = FutureProvider<List<MemoryModel>>((ref) async {
  final dbService = ref.watch(databaseServiceProvider);
  return dbService.getMemories();
});

// A controller to handle mutation actions (create, delete, update)
final memoryControllerProvider = Provider<MemoryController>((ref) {
  return MemoryController(ref);
});

class MemoryController {
  final Ref _ref;

  MemoryController(this._ref);

  DatabaseService get _db => _ref.read(databaseServiceProvider);

  Future<void> createMemory(String content, List<String> tags) async {
    final newMemory = MemoryModel(
      id: '', // Supabase will generate this
      userId:
          '', // DB ignores this on insert, uses auth.uid() automatically via RLS default
      content: content,
      tags: tags,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _db.createMemory(newMemory);
    _ref.invalidate(memoriesProvider); // Refresh the list
  }

  Future<void> togglePin(MemoryModel memory) async {
    final updated = MemoryModel(
      id: memory.id,
      userId: memory.userId,
      content: memory.content,
      tags: memory.tags,
      isPinned: !memory.isPinned,
      isDeleted: memory.isDeleted,
      createdAt: memory.createdAt,
      updatedAt: DateTime.now(),
    );
    await _db.updateMemory(updated);
    _ref.invalidate(memoriesProvider);
  }

  Future<void> updateMemory(MemoryModel updated) async {
    await _db.updateMemory(updated);
    _ref.invalidate(memoriesProvider);
  }

  Future<void> deleteMemory(String id) async {
    await _db.softDeleteMemory(id);
    _ref.invalidate(memoriesProvider);
  }
}
