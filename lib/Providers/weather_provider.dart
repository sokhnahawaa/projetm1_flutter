import 'package:flutter/foundation.dart';
import '../services/weather_service.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService service;
  double? temperature;

  WeatherProvider(this.service);

  Future<void> updateTemp(double lat, double lon) async {
    temperature = await service.currentTemperature(lat, lon);
    notifyListeners();
  }
}
