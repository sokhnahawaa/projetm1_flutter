import 'dart:convert';
import 'api_client.dart';

// J’ai créé ce service pour gérer l’inscription et la connexion de l’utilisateur
class AuthService {
  final ApiClient api; // Je stocke l’instance de mon client API
  AuthService(this.api);

  /// Inscription d’un nouvel utilisateur
  Future<Map<String, dynamic>?> register(String email, String password) async {
    try {
      // J’envoie la requête POST à l’API avec l’email et le mot de passe
      final r = await api.post(
        'main.php?request=register',
        {"email": email, "password": password},
      );

      // Si l’API ne retourne pas de données, je retourne null
      if (r.data == null) return null;

      // Je convertis toujours la réponse en Map pour pouvoir l’utiliser facilement
      Map<String, dynamic> jsonData;
      if (r.data is String) {
        jsonData = json.decode(r.data);
      } else if (r.data is Map<String, dynamic>) {
        jsonData = r.data;
      } else {
        return null; // Si le format est inattendu, je retourne null
      }

      return jsonData;
    } catch (e) {
      // Je capture toute exception pour éviter que l’application plante
      print("Exception register : $e");
      return null;
    }
  }

  /// Connexion d’un utilisateur existant
  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      // J’envoie la requête POST à l’API avec l’email et le mot de passe
      final r = await api.post(
        'main.php?request=login',
        {"email": email, "password": password},
      );

      // Si l’API ne retourne pas de données, je retourne null
      if (r.data == null) return null;

      // Je convertis toujours la réponse en Map pour pouvoir l’utiliser facilement
      Map<String, dynamic> jsonData;
      if (r.data is String) {
        jsonData = json.decode(r.data);
      } else if (r.data is Map<String, dynamic>) {
        jsonData = r.data;
      } else {
        return null; // Si le format est inattendu, je retourne null
      }

      return jsonData;
    } catch (e) {
      // Je capture toute exception pour éviter que l’application plante
      print("Exception login : $e");
      return null;
    }
  }
}
