import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo.dart';

class TodoService {
  final String baseUrl;

  TodoService(this.baseUrl);

  Future<List<Todo>> fetchTodos(int accountId) async {
    final url = Uri.parse("${baseUrl}todos");
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'account_id': accountId}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data is List) {
        return data.map((e) => Todo.fromJson(e)).toList();
      } else if (data is Map && data.containsKey('data')) {
        final list = data['data'] as List;
        return list.map((e) => Todo.fromJson(e)).toList();
      }
      return [];
    }
    throw Exception('Erreur fetchTodos: ${res.statusCode} ${res.body}');
  }

  Future<int?> insertTodo(Todo t) async {
    final url = Uri.parse("${baseUrl}inserttodo");
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'account_id': t.accountId,
        'date': t.date.toIso8601String().split('T').first,
        'todo': t.title,
        'done': t.done ? 1 : 0,
      }),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data is Map && data.containsKey('todo_id')) {
        return data['todo_id'] as int?;
      }
    }
    print("Erreur insertTodo: ${res.statusCode} ${res.body}");
    return null;
  }

  Future<bool> updateTodo(Todo t) async {
    final url = Uri.parse("${baseUrl}updatetodo");
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(t.toUpdatePayload()),
    );
    return res.statusCode == 200;
  }

  Future<bool> deleteTodo(int todoId) async {
    final url = Uri.parse("${baseUrl}deletetodo");
    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'todo_id': todoId}),
    );
    return res.statusCode == 200;
  }
}
