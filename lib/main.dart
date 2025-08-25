import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/todo.dart';
import 'providers/auth_provider.dart';
import 'providers/todo_provider.dart';
import 'providers/connectivity_provider.dart';
import 'providers/location_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/sync_provider.dart';

import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/todo_service.dart';
import 'services/location_service.dart';
import 'services/weather_service.dart';
import 'services/profile_service.dart';
import 'services/local_db.dart';

import 'repositories/todo_repository.dart';
import 'app.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final localDb = LocalDb();
  final todoService = TodoService("http://192.168.1.40/todo_api/todo/");
  final todoRepository = TodoRepository(localDb, todoService);

  final api = ApiClient();
  final authService = AuthService(api);
  final locationService = LocationService();
  final weatherService = WeatherService();
  final profileService = ProfileService();

  final authProvider = AuthProvider(authService);
  final todoProvider = TodoProvider(todoRepository);
  final profileProvider = ProfileProvider(profileService);
  final locationProvider = LocationProvider(locationService);
  final weatherProvider = WeatherProvider(weatherService);
  final connectivityProvider = ConnectivityProvider();
  final syncProvider = SyncProvider();

  await authProvider.loadSession();
  await profileProvider.init();

  // Ici on lance l'UI rapidement
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: connectivityProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: todoProvider),
        ChangeNotifierProvider.value(value: locationProvider),
        ChangeNotifierProvider.value(value: weatherProvider),
        ChangeNotifierProvider.value(value: profileProvider),
        ChangeNotifierProvider.value(value: syncProvider),
      ],
      child: const TodoAppWrapper(),
    ),
  );

  // Chargements réseau après le lancement de l'UI
  if (authProvider.isLogged) {
    todoProvider.initForUser(authProvider.session!.accountId);
    locationProvider.load().then((_) {
      if (locationProvider.lat != null && locationProvider.lon != null) {
        weatherProvider.updateTemp(locationProvider.lat!, locationProvider.lon!);
      }
    });
  }
}
