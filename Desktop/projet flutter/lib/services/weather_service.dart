import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

class WeatherService {
  // Remplace par ta clé API OpenWeatherMap
  static const String _apiKey = '27058be5ffc061e1a30d5cea6e2e8bbf';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';

  Future<Weather> getWeatherByCity(String city) async {
    // Clé non configurée → données de démo
    if (_apiKey == 'YOUR_OPENWEATHERMAP_API_KEY' || _apiKey.isEmpty) {
      return _getMockWeather(city);
    }

    final url = Uri.parse(
      '$_baseUrl/weather?q=$city&appid=$_apiKey&lang=fr',
    );

    try {
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Weather.fromJson(json.decode(response.body));
      } else if (response.statusCode == 401) {
        return _getMockWeather(city); // fallback si clé invalide
      } else if (response.statusCode == 404) {
        throw Exception('Ville introuvable');
      } else {
        throw Exception('Erreur météo: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('Ville introuvable')) rethrow;
      return _getMockWeather(city); // fallback si pas de réseau
    }
  }

  /// Données météo de démo (utilisées sans clé API)
  Weather _getMockWeather(String city) {
    return Weather(
      cityName: city,
      temperature: 22.0,
      feelsLike: 21.0,
      description: 'ciel dégagé',
      iconCode: '01d',
      humidity: 55,
      windSpeed: 3.5,
      main: 'Clear',
    );
  }

  Future<Weather> getWeatherByCoords(double lat, double lon) async {
    final url = Uri.parse(
      '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&lang=fr',
    );

    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return Weather.fromJson(json.decode(response.body));
    } else {
      throw Exception('Erreur météo: ${response.statusCode}');
    }
  }
}
