import 'package:geolocator/geolocator.dart';

// J’ai créé ce service pour récupérer la position actuelle de l’utilisateur
class LocationService {
  // Cette fonction me permet d’obtenir la latitude et la longitude actuelles
  Future<Position?> currentPosition() async {
    // Je vérifie d’abord si le service de localisation est activé
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return null; // Si le service n’est pas activé, je retourne null

    // Je vérifie les permissions de localisation
    LocationPermission perm = await Geolocator.checkPermission();

    // Si l’utilisateur n’a pas encore donné la permission, je la demande
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    // Si l’utilisateur refuse définitivement ou temporairement, je retourne null
    if (perm == LocationPermission.deniedForever || perm == LocationPermission.denied) {
      return null;
    }

    // Si tout est ok, je récupère la position avec la meilleure précision possible
    return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }
}
