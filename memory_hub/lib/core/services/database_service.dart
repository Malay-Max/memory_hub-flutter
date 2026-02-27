import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:memory_hub/core/models/memory_model.dart';
import 'package:memory_hub/core/models/event_model.dart';
import 'package:memory_hub/core/models/task_model.dart';
import 'package:memory_hub/features/auth/providers/auth_provider.dart';

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService(ref.watch(supabaseClientProvider));
});

class DatabaseService {
  final SupabaseClient _supabase;

  DatabaseService(this._supabase);

  // --- MEMORIES ---

  Future<List<MemoryModel>> getMemories({bool includeDeleted = false}) async {
    var query = _supabase.from('memories').select();
    if (!includeDeleted) {
      query = query.eq('is_deleted', false);
    }
    final response = await query.order('created_at', ascending: false);
    return response.map((json) => MemoryModel.fromJson(json)).toList();
  }

  Future<void> createMemory(MemoryModel memory) async {
    final data = memory.toJson();
    data.remove('id'); // let db generate id
    data.remove('user_id'); // let db generate user_id
    await _supabase.from('memories').insert(data);
  }

  Future<void> updateMemory(MemoryModel memory) async {
    final data = memory.toJson();
    data['updated_at'] = DateTime.now().toIso8601String();
    await _supabase.from('memories').update(data).eq('id', memory.id);
  }

  Future<void> softDeleteMemory(String id) async {
    await _supabase.from('memories').update({'is_deleted': true}).eq('id', id);
  }

  // --- EVENTS ---

  Future<List<EventModel>> getEvents({bool includeDeleted = false}) async {
    var query = _supabase.from('events').select();
    if (!includeDeleted) {
      query = query.eq('is_deleted', false);
    }
    final response = await query.order('event_date', ascending: true);
    return response.map((json) => EventModel.fromJson(json)).toList();
  }

  Future<void> createEvent(EventModel event) async {
    final data = event.toJson();
    data.remove('id');
    data.remove('user_id');
    await _supabase.from('events').insert(data);
  }

  Future<void> updateEvent(EventModel event) async {
    await _supabase.from('events').update(event.toJson()).eq('id', event.id);
  }

  Future<void> softDeleteEvent(String id) async {
    await _supabase.from('events').update({'is_deleted': true}).eq('id', id);
  }

  // --- TASKS ---

  Future<List<TaskModel>> getTasks({bool includeDeleted = false}) async {
    var query = _supabase.from('tasks').select();
    if (!includeDeleted) {
      query = query.eq('is_deleted', false);
    }
    final response = await query.order('created_at', ascending: false);
    return response.map((json) => TaskModel.fromJson(json)).toList();
  }

  Future<void> createTask(TaskModel task) async {
    final data = task.toJson();
    data.remove('id');
    data.remove('user_id');
    await _supabase.from('tasks').insert(data);
  }

  Future<void> updateTask(TaskModel task) async {
    await _supabase.from('tasks').update(task.toJson()).eq('id', task.id);
  }

  Future<void> softDeleteTask(String id) async {
    await _supabase.from('tasks').update({'is_deleted': true}).eq('id', id);
  }
}
