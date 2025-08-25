import 'package:flutter/material.dart';
import '../../models/todo.dart';

// J’ai créé ce widget pour afficher une tâche dans la liste de manière claire
class TodoItemTile extends StatelessWidget {
  final Todo todo; // Je stocke la tâche à afficher
  final VoidCallback onEdit; // Je déclenche cette fonction si l’utilisateur veut modifier
  final ValueChanged<bool> onToggle; // Je déclenche cette fonction quand on coche/décoche la tâche
  final VoidCallback onDelete; // Je déclenche cette fonction pour supprimer la tâche

  const TodoItemTile({
    super.key,
    required this.todo,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      // Je montre une checkbox pour marquer la tâche comme faite ou non
      leading: Checkbox(
        value: todo.done,
        onChanged: (v) => onToggle(v ?? false), // J’assure que la valeur n’est jamais null
      ),
      // Je montre le titre de la tâche, barré si elle est accomplie
      title: Text(
        todo.title,
        style: TextStyle(
          decoration: todo.done ? TextDecoration.lineThrough : null,
        ),
      ),
      // Je montre la date et le statut de synchronisation de la tâche
      subtitle: Text('${todo.date.toIso8601String().split("T").first} • ${todo.syncStatus}'),
      // Je propose un menu pour modifier ou supprimer la tâche
      trailing: PopupMenuButton(
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'edit', child: Text('Modifier')),
          const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
        ],
        onSelected: (v) => v == 'edit' ? onEdit() : onDelete(), // Je déclenche l’action correspondante
      ),
    );
  }
}
