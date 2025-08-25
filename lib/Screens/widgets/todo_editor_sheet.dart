import 'package:flutter/material.dart';

// J’ai créé ce widget pour permettre à l’utilisateur de créer ou modifier une tâche
class TodoEditorSheet extends StatefulWidget {
  final String? initialTitle; // Je garde le titre initial si on édite une tâche existante
  final DateTime? initialDate; // Je garde la date initiale si on édite
  final void Function(String title, DateTime date) onSubmit; // Callback quand l’utilisateur enregistre

  const TodoEditorSheet({
    super.key,
    this.initialTitle,
    this.initialDate,
    required this.onSubmit,
  });

  @override
  State<TodoEditorSheet> createState() => _TodoEditorSheetState();
}

class _TodoEditorSheetState extends State<TodoEditorSheet> {
  late final TextEditingController _ctl; // Je gère le texte du champ de saisie
  late final ValueNotifier<DateTime> _dateNotifier; // Je gère la date sélectionnée

  @override
  void initState() {
    super.initState();
    // J’initialise le controller avec le titre existant ou vide
    _ctl = TextEditingController(text: widget.initialTitle ?? '');
    // J’initialise le notifier avec la date existante ou aujourd’hui
    _dateNotifier = ValueNotifier(widget.initialDate ?? DateTime.now());
  }

  @override
  void dispose() {
    // Je libère les ressources quand le widget est détruit
    _ctl.dispose();
    _dateNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Je m’assure que le clavier ne cache pas le contenu
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Champ de saisie pour le titre de la tâche
          TextField(
            controller: _ctl,
            decoration: const InputDecoration(labelText: 'Votre tâche'),
          ),
          const SizedBox(height: 8),
          // J’affiche la date sélectionnée et un bouton pour la changer
          ValueListenableBuilder<DateTime>(
            valueListenable: _dateNotifier,
            builder: (_, date, __) {
              return Row(
                children: [
                  Text('Date: ${date.toIso8601String().split("T").first}'),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      // J’ouvre le sélecteur de date quand l’utilisateur clique
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        initialDate: date,
                      );
                      if (picked != null) {
                        // Je mets à jour la date sélectionnée
                        _dateNotifier.value = picked;
                      }
                    },
                    child: const Text('Changer'),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          // Bouton pour enregistrer la tâche
          ElevatedButton(
            onPressed: () {
              // Je déclenche le callback avec le texte et la date sélectionnée
              widget.onSubmit(_ctl.text.trim(), _dateNotifier.value);
              // Je ferme le sheet après l’enregistrement
              Navigator.of(context).pop();
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
