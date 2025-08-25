class Todo {
  int? id;
  int accountId;
  DateTime date;
  String title;
  bool done;
  String syncStatus;
  DateTime updatedAt;

  Todo({
    this.id,
    required this.accountId,
    required this.date,
    required this.title,
    this.done = false,
    this.syncStatus = 'pending',
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'status': done ? 1 : 0,
        'createdTime': date.toIso8601String(),
      };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as int?,
        title: json['title'] as String,
        date: DateTime.parse(json['createdTime'] as String),
        done: (json['status'] as int) == 1,
        accountId: json['accountId'] ?? 0,
        syncStatus: 'synced',
      );

  Map<String, dynamic> toInsertPayload() => {
        'title': title,
        'done': done ? 1 : 0,
        'date': date.toIso8601String(),
        'account_id': accountId,
      };

  Map<String, dynamic> toUpdatePayload() => {
        'todo_id': id,
        'title': title,
        'done': done ? 1 : 0,
        'date': date.toIso8601String(),
      };

  factory Todo.fromServer(Map<String, dynamic> json, int accountId) => Todo(
        id: json['todo_id'] as int?,
        title: json['title'] as String,
        done: json['done'] == 1,
        date: DateTime.parse(json['date'] as String),
        accountId: accountId,
        syncStatus: 'synced',
      );
}
