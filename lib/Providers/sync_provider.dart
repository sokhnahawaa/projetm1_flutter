import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'connectivity_provider.dart';
import 'todo_provider.dart';

class SyncProvider extends ChangeNotifier {
  bool _syncing = false;
  bool get syncing => _syncing;

  Future<void> maybeSync(context) async {
    final online = context.read<ConnectivityProvider>().online;
    if (!online || _syncing) return;

    _syncing = true;
    notifyListeners();

    try {
      await context.read<TodoProvider>().pushPending();
      await context.read<TodoProvider>().refreshFromServer();
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }
}
