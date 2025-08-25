import '../models/todo.dart';
import '../services/local_db.dart';
import '../services/todo_service.dart';

class TodoRepository {
  final LocalDb localDb;
  final TodoService remote;

  TodoRepository(this.localDb, this.remote);

  Future<List<Todo>> allLocal(int accountId) => localDb.getAll(accountId);
  Future<void> addLocal(Todo t) async => await localDb.insert(t);
  Future<void> putLocal(Todo t) async => await localDb.update(t);
  Future<void> deleteLocal(Todo t) async => await localDb.delete(t.id);

  Future<void> addRemote(Todo t) async {
    try {
      final newId = await remote.insertTodo(t);
      if (newId != null) t.id = newId;
      t.syncStatus = 'synced';
      await putLocal(t);
    } catch (_) {
      t.syncStatus = 'pending';
      await putLocal(t);
    }
  }

  Future<void> deleteRemoteAndLocal(Todo t) async {
    if (t.id != null) {
      try { await remote.deleteTodo(t.id!); } catch (_) {}
    }
    await deleteLocal(t);
  }

  Future<void> syncFromServer(int accountId) async {
    try {
      final remoteList = await remote.fetchTodos(accountId);
      for (final r in remoteList) {
        r.syncStatus = 'synced';
        await putLocal(r);
      }
    } catch (_) {}
  }

  Future<void> pushPending(int accountId) async {
    final pendings = await localDb.getPending(accountId);
    for (final t in pendings) {
      try { await addRemote(t); } catch (_) {}
    }
  }
}
