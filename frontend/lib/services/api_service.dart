import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static final String baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:3000');

  static Future<Map<String, dynamic>> classifyAndSave(String content) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/classify'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'content': content}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to classify content: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> fetchNotes({
    int limit = 50,
    int offset = 0,
    String? tag,
  }) async {
    final params = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    if (tag != null) params['tag'] = tag;

    final response = await http.get(
      Uri.parse('$baseUrl/api/notes').replace(queryParameters: params),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch notes');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['data'] as List).cast<Map<String, dynamic>>();
  }

  static Future<List<Map<String, dynamic>>> fetchTodos({
    int limit = 50,
    int offset = 0,
    bool? completed,
    String? tag,
  }) async {
    final params = <String, String>{
      'limit': limit.toString(),
      'offset': offset.toString(),
    };
    if (completed != null) params['completed'] = completed.toString();
    if (tag != null) params['tag'] = tag;

    final response = await http.get(
      Uri.parse('$baseUrl/api/todos').replace(queryParameters: params),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch todos');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['data'] as List).cast<Map<String, dynamic>>();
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

    final response = await http.patch(
      Uri.parse('$baseUrl/api/todos/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(updateData),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update todo');
    }
  }

  static Future<void> deleteTodo(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/api/todos/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete todo');
    }
  }
}
