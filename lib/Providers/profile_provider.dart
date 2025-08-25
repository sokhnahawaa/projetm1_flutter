import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/profile_service.dart';

// J’ai créé ce provider pour gérer la photo de profil de l’utilisateur
class ProfileProvider extends ChangeNotifier {
  final ProfileService service; // Je stocke le service qui gère la sélection et persistance de l’image
  late Box _box; // Je garde la boîte Hive pour stocker le chemin de la photo
  File? file; // Je garde le fichier de la photo actuelle

  ProfileProvider(this.service);

  // J’initialise le provider en chargeant la photo depuis Hive
  Future<void> init() async {
    _box = await Hive.openBox('profile'); // J’ouvre la boîte Hive
    final path = _box.get('photo_path') as String?; // Je récupère le chemin sauvegardé
    if (path != null) file = File(path); // Si j’ai un chemin, je crée un File
    notifyListeners(); // Je notifie les widgets que la photo est prête
  }

  // Cette fonction permet à l’utilisateur de choisir une nouvelle photo
  Future<void> pick() async {
    final f = await service.pickAndPersist(); // Je demande au service de choisir et sauvegarder l’image
    if (f != null) {
      await _box.put('photo_path', f.path); // Je sauvegarde le nouveau chemin dans Hive
      file = f; // Je mets à jour le fichier courant
      notifyListeners(); // Je notifie les widgets pour qu’ils affichent la nouvelle photo
    }
  }
}
