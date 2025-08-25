import 'package:dio/dio.dart';

// J’ai créé ce client API pour centraliser toutes mes requêtes HTTP
// Dio est une bibliothèque qui me permet de faire des requêtes HTTP plus facilement
// et de gérer la configuration, les erreurs, le timeout et les headers automatiquement
class ApiClient {
  final Dio _dio; // Je stocke l’instance de Dio pour effectuer les requêtes

  // J’ai défini l’URL de base de mon API
  static const baseUrl = 'http://192.168.1.40/todo_api/todo/';

  ApiClient()
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl, // Je configure l’URL de base
          connectTimeout: const Duration(seconds: 15), 
          receiveTimeout: const Duration(seconds: 15), 
          headers: {"Content-Type": "application/json"}, // J’indique que j’envoie du JSON
        ));

  // Cette fonction me permet d’envoyer des requêtes POST à mon API
  Future<Response<T>> post<T>(String path, Map<String, dynamic> data) async {
    try {
      // J’envoie les données à l’API et j’attends la réponse
      final response = await _dio.post<T>(path, data: data);
      return response;
    } catch (e) {
      // Je logge l’erreur pour pouvoir la corriger si besoin
      print("Dio post error: $e");
      rethrow; // Je relance l’exception pour que l’appelant puisse la gérer
    }
  }
}
