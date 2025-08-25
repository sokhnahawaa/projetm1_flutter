import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/todo_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/location_provider.dart';
import '../providers/weather_provider.dart';
import '../providers/sync_provider.dart';

import 'widgets/todo_item_tile.dart';
import 'widgets/todo_editor_sheet.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final weather = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Tâches'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (r) => false,
              );
            },
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<SyncProvider>().maybeSync(context);
          final loc = context.read<LocationProvider>();
          if (loc.lat != null && loc.lon != null) {
            await context.read<WeatherProvider>().updateTemp(loc.lat!, loc.lon!);
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Partie de la photo de profil et de la météo mise en commentaire ---
            Text(
              auth.session?.email ?? 'Utilisateur inconnu',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              weather.temperature != null
                  ? 'Température: ${weather.temperature!.toStringAsFixed(1)}°C'
                  : 'Météo indisponible',
            ),
            const SizedBox(height: 16),

            // recherche
            TextField(
              onChanged: (q) => context.read<TodoProvider>().setQuery(q),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Rechercher une tâche...',
              ),
            ),
            const SizedBox(height: 12),

            // sections
            const Text('À faire',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Consumer<TodoProvider>(
              builder: (_, TodoProvider p, __) {
                final list = p.pending;
                if (list.isEmpty) {
                  return const ListTile(title: Text('Rien à faire '));
                }
                return Column(
                  children: list
                      .map(
                        (t) => TodoItemTile(
                          todo: t,
                          onToggle: (v) async {
                            await p.toggleDone(t, v);
                            await context.read<SyncProvider>().maybeSync(context);
                          },
                          onEdit: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => TodoEditorSheet(
                                initialTitle: t.title,
                                initialDate: t.date,
                                onSubmit: (title, date) async {
                                  await p.updateTitle(t, title, date);
                                  await context.read<SyncProvider>().maybeSync(context);
                                },
                              ),
                            );
                          },
                          onDelete: () async {
                            await p.removeTodo(t);
                          },
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 16),

            const Text('Accomplies (historique)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Consumer<TodoProvider>(
              builder: (_, TodoProvider p, __) {
                final list = p.completed;
                if (list.isEmpty) {
                  return const ListTile(title: Text('Aucune tâche accomplie'));
                }
                return Column(
                  children: list
                      .map(
                        (t) => TodoItemTile(
                          todo: t,
                          onToggle: (v) async {
                            await p.toggleDone(t, v);
                            await context.read<SyncProvider>().maybeSync(context);
                          },
                          onEdit: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => TodoEditorSheet(
                                initialTitle: t.title,
                                initialDate: t.date,
                                onSubmit: (title, date) async {
                                  await p.updateTitle(t, title, date);
                                  await context.read<SyncProvider>().maybeSync(context);
                                },
                              ),
                            );
                          },
                          onDelete: () async {
                            await p.removeTodo(t);
                          },
                        ),
                      )
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (_) => TodoEditorSheet(
              onSubmit: (title, date) async {
                await context.read<TodoProvider>().addTodo(title, date);
                await context.read<SyncProvider>().maybeSync(context);
              },
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
      ),
    );
  }
}