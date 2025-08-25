import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// J’ai créé cet écran pour afficher un indicateur de chargement
// pendant que l’application vérifie la session de l’utilisateur
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(), // Je montre que l’application est en cours de chargement
      ),
    );
  }
}

// C’est le wrapper principal de mon application
// Je décide ici quelle page afficher selon l’état de connexion de l’utilisateur
class TodoAppWrapper extends StatelessWidget {
  const TodoAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>(); // Je récupère l’état d’authentification

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo M1',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      // Ici je choisis quel écran afficher :
      // - SplashScreen si l’application est en train de charger
      // - HomeScreen si l’utilisateur est connecté
      // - LoginScreen sinon
      home: auth.isLoading
          ? const SplashScreen()
          : (auth.isLogged ? const HomeScreen() : const LoginScreen()),
    );
  }
}
