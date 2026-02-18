import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final _client = Supabase.instance.client;

  static Future<List<Map<String, dynamic>>> fetchNotes({
    int limit = 50,
    int offset = 0,
    String? tag,
  }) async {
    final response = await _client
        .from('notes')
        .select()
        .range(offset, offset + limit - 1)
        .order('created_at', ascending: false);

    List<dynamic> data = response;
    if (tag != null) {
      data = data.where((note) {
        final tags = note['tags'] as List<dynamic>?;
        return tags?.contains(tag) ?? false;
      }).toList();
    }

    return data.cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> fetchTodos({
    int limit = 50,
    int offset = 0,
    bool? completed,
    String? tag,
  }) async {
    var query = _client
        .from('todos')
        .select()
        .range(offset, offset + limit - 1)
        .order('created_at', ascending: false);

    if (completed != null) {
      query = query.eq('is_completed', completed);
    }

    final response = await query;
    List<dynamic> data = response;

    if (tag != null) {
      data = data.where((todo) {
        final tags = todo['tags'] as List<dynamic>?;
        return tags?.contains(tag) ?? false;
      }).toList();
    }

    return data.cast<Map<String, dynamic>>();
  }

  static Future<void> updateTodo(
    String id, {
    bool? isCompleted,
    String? content,
    String? dueDate,
    List<String>? tags,
  }) async {
    final updateData = <String, dynamic>{};
    if (isCompleted != null) updateData['is_completed'] = isCompleted;
    if (content != null) updateData['content'] = content;
    if (dueDate != null) updateData['due_date'] = dueDate;
    if (tags != null) updateData['tags'] = tags;

    await _client
        .from('todos')
        .update(updateData)
        .eq('id', id);
  }

  static Future<void> deleteTodo(String id) async {
    await _client
        .from('todos')
        .delete()
        .eq('id', id);
  }
}
