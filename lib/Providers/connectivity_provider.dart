import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

// J’ai créé ce provider pour surveiller l’état de connexion internet
class ConnectivityProvider extends ChangeNotifier {
  bool _online = true; // Je garde l’état de connexion
  bool get online => _online; // Je fournis l’état aux widgets qui écoutent

  ConnectivityProvider() {
    // J’écoute les changements de connectivité en temps réel
    Connectivity().onConnectivityChanged.listen((res) {
      // Je vérifie si on est connecté via wifi ou mobile
      final nowOnline = res.any((r) => r == ConnectivityResult.mobile || r == ConnectivityResult.wifi);
      if (nowOnline != _online) { // Si l’état a changé
        _online = nowOnline; // Je mets à jour l’état
        notifyListeners(); // Je notifie les widgets pour mettre à jour l’UI
      }
    });
    _init(); // Je fais un check initial au lancement
  }

  // Je vérifie la connexion au démarrage
  Future<void> _init() async {
    final res = await Connectivity().checkConnectivity();
    _online = res.any((r) => r == ConnectivityResult.mobile || r == ConnectivityResult.wifi);
    notifyListeners(); // Je notifie les widgets pour mettre à jour l’UI
  }
}
