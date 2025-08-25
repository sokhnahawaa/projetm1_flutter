import 'dart:convert';
import 'package:http/http.dart' as http;

// J’ai créé ce service pour récupérer la température actuelle depuis une API météo
class WeatherService {
  // Cette fonction me permet d’obtenir la température actuelle pour une latitude et une longitude
  Future<double?> currentTemperature(double lat, double lon) async {
    // Je construis l’URL de l’API avec les coordonnées passées en paramètre
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current_weather=true',
    );

    // J’envoie la requête HTTP GET à l’API
    final r = await http.get(uri);

    // Si la requête échoue, je retourne null pour éviter un crash
    if (r.statusCode != 200) return null;

    // Je décode la réponse JSON en Map
    final m = json.decode(r.body) as Map<String, dynamic>;

    // Je récupère la section 'current_weather' qui contient la température
    final cw = m["current_weather"] as Map<String, dynamic>?;

    // Je retourne la température en double, ou null si elle n’est pas disponible
    return (cw?["temperature"] as num?)?.toDouble();
  }
}
