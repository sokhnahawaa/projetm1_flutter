import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

// Je crée une classe pour stocker les infos de session de l’utilisateur
class AccountSession {
  final int accountId; // Je garde l’ID de l’utilisateur
  final String email;  // Je garde l’email de l’utilisateur
  AccountSession({required this.accountId, required this.email});
}

// J’ai créé ce provider pour gérer l’authentification et la session utilisateur
class AuthProvider extends ChangeNotifier {
  final AuthService service; // Je stocke le service qui communique avec l’API
  bool isLoading = false;    // Je garde l’état de chargement pour l’UI
  AccountSession? session;   // Je garde la session actuelle

  AuthProvider(this.service);

  bool get isLogged => session != null; // Je vérifie si l’utilisateur est connecté

  // Je charge la session au démarrage (ici, je la réinitialise pour simplifier)
  Future<void> loadSession() async {
    session = null;
    notifyListeners(); // Je notifie l’UI
  }

  // Je gère la connexion
  Future<bool> login(String email, String password) async {
    isLoading = true;
    notifyListeners(); // Je notifie l’UI que ça charge

    try {
      final data = await service.login(email, password);

      if (data == null || !data.containsKey('data')) {
        if (kDebugMode) print("Login échoué : réponse vide ou invalide");
        return false;
      }

      final d = data['data'];
      final accountId = int.parse(d['account_id'].toString());
      final userEmail = d['email'].toString();

      session = AccountSession(accountId: accountId, email: userEmail); //  crée la session
      return true;
    } catch (e) {
      if (kDebugMode) print("Exception login : $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners(); // si le chargement est terminé
    }
  }

  // gestion de  l’inscription
  Future<bool> register(String email, String password) async {
    isLoading = true;
    notifyListeners();

    try {
      final data = await service.register(email, password);

      if (data == null) {
        if (kDebugMode) print("Register échoué : réponse vide");
        return false;
      }

      if (data.containsKey('error')) {
        if (kDebugMode) print("Erreur d'inscription : ${data['error']}");
        return false;
      }

      if (data.containsKey('data')) {
        final value = data['data'];
        if (value is String) {
          if (kDebugMode) print("Inscription réussie : $value");
          return true; // redirection vers login
        } else if (value is Map<String, dynamic>) {
          final accountId = int.parse(value['account_id'].toString());
          session = AccountSession(accountId: accountId, email: value['email'].toString()); // Je crée la session
          return true;
        }
      }

      return false;
    } catch (e) {
      if (kDebugMode) print("Exception register : $e");
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Je gère la déconnexion
  Future<void> logout() async {
    session = null; //  supprime ici  la session de l'utilisateur
    notifyListeners(); // ettre à jour
  }
}
