import 'package:flutter/foundation.dart';
import '../models/todo.dart';
import '../repositories/todo_repository.dart';

class TodoProvider extends ChangeNotifier {
  final TodoRepository repo;
  int? _accountId;
  List<Todo> _items = [];
  String _query = '';

  List<Todo> get items => _query.isEmpty
      ? _items
      : _items.where((t) => t.title.toLowerCase().contains(_query.toLowerCase())).toList();
  List<Todo> get completed => items.where((t) => t.done).toList();
  List<Todo> get pending => items.where((t) => !t.done).toList();

  TodoProvider(this.repo);

  Future<void> initForUser(int accountId) async {
    _accountId = accountId;
    await repo.syncFromServer(accountId);
    _items = await repo.allLocal(accountId);
    notifyListeners();
  }

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  Future<void> refreshFromServer() async {
    if (_accountId == null) return;
    await repo.syncFromServer(_accountId!);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }

  Future<void> pushPending() async {
    if (_accountId == null) return;
    await repo.pushPending(_accountId!);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }

  Future<void> addTodo(String title, DateTime date) async {
    if (_accountId == null) return;
    final t = Todo(accountId: _accountId!, title: title, date: date);
    await repo.addLocal(t);
    await repo.pushPending(_accountId!);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }

  Future<void> toggleDone(Todo t, bool value) async {
    if (_accountId == null) return;
    t.done = value;
    t.syncStatus = 'pending';
    await repo.putLocal(t);
    await repo.pushPending(_accountId!);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }

  Future<void> updateTitle(Todo t, String newTitle, DateTime newDate) async {
    if (_accountId == null) return;
    t.title = newTitle;
    t.date = newDate;
    t.syncStatus = 'pending';
    await repo.putLocal(t);
    await repo.pushPending(_accountId!);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }

  Future<void> removeTodo(Todo t) async {
    if (_accountId == null) return;
    await repo.deleteRemoteAndLocal(t);
    _items = await repo.allLocal(_accountId!);
    notifyListeners();
  }
}
