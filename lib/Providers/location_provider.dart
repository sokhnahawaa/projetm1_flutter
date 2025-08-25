import 'package:flutter/foundation.dart';
import '../services/location_service.dart';

// J’ai créé ce provider pour gérer la position géographique de l’utilisateur
class LocationProvider extends ChangeNotifier {
  final LocationService service; // Je garde le service qui récupère la position
  double? lat; // Je garde la latitude
  double? lon; // Je garde la longitude

  LocationProvider(this.service);

  // Je charge la position actuelle de l’utilisateur
  Future<void> load() async {
    final pos = await service.currentPosition(); // J’appelle le service pour récupérer la position
    if (pos != null) {
      lat = pos.latitude; // Je stocke la latitude
      lon = pos.longitude; // Je stocke la longitude
      notifyListeners(); // Je notifie les widgets pour mettre à jour l’UI
    }
  }
}
