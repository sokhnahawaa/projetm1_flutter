import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

// J’ai créé ce service pour gérer la photo de profil de l’utilisateur
class ProfileService {
  final ImagePicker _picker = ImagePicker(); // Je configure l’image picker pour choisir une photo

  // Cette fonction permet à l’utilisateur de choisir une photo dans sa galerie
  // et de la sauvegarder localement pour la garder même après fermeture de l’app
  Future<File?> pickAndPersist() async {
    // Je demande à l’utilisateur de sélectionner une image depuis la galerie
    // Je réduis la qualité pour ne pas trop alourdir l’application
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    // Si l’utilisateur n’a rien choisi, je retourne null
    if (file == null) return null;

    // Je récupère le dossier où je peux stocker des fichiers persistants
    final dir = await getApplicationDocumentsDirectory();

    // Je définis le chemin du fichier final
    final dest = File('${dir.path}/profile.jpg');

    // Je copie l’image choisie vers mon dossier local et je retourne le fichier
    return File(file.path).copy(dest.path);
  }
}
