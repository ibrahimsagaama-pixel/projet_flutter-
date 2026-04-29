import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/court.dart';

class CourtService {
  // MockAPI endpoint — remplace par ton propre endpoint MockAPI
  static const String _baseUrl =
      'https://67f5d9c9913986b16fa5e5e5.mockapi.io/api/v1';

  Future<List<Court>> getCourts() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/courts'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Court.fromJson(json)).toList();
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      // Retourne des données de démo si l'API est indisponible
      return _getMockCourts();
    }
  }

  Future<Court?> getCourtById(String id) async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/courts/$id'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return Court.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Données de démo utilisées si MockAPI est indisponible
  List<Court> _getMockCourts() {
    return [
      Court(
        id: '1',
        name: 'Terrain Central',
        location: 'Tunis Centre',
        type: 'indoor',
        pricePerHour: 80.0,
        imageUrl: 'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?w=400',
        rating: 4.8,
        isAvailable: true,
        amenities: ['Vestiaires', 'Douches', 'Parking', 'Café'],
      ),
      Court(
        id: '2',
        name: 'Padel Soleil',
        location: 'Sfax',
        type: 'outdoor',
        pricePerHour: 50.0,
        imageUrl: 'https://images.unsplash.com/photo-1599474924187-334a4ae5bd3c?w=400',
        rating: 4.5,
        isAvailable: true,
        amenities: ['Parking', 'Éclairage'],
      ),
      Court(
        id: '3',
        name: 'Club Elite Padel',
        location: 'Sousse',
        type: 'indoor',
        pricePerHour: 100.0,
        imageUrl: 'https://images.unsplash.com/photo-1626224583764-f87db24ac4ea?w=400',
        rating: 4.9,
        isAvailable: true,
        amenities: ['Vestiaires', 'Douches', 'Parking', 'Restaurant', 'Pro Shop'],
      ),
      Court(
        id: '4',
        name: 'Open Air Padel',
        location: 'Bizerte',
        type: 'outdoor',
        pricePerHour: 55.0,
        imageUrl: 'https://images.unsplash.com/photo-1551698618-1dfe5d97d256?w=400',
        rating: 4.2,
        isAvailable: false,
        amenities: ['Parking'],
      ),
      Court(
        id: '5',
        name: 'Padel Academy',
        location: 'Monastir',
        type: 'indoor',
        pricePerHour: 90.0,
        imageUrl: 'https://images.unsplash.com/photo-1554068865-24cecd4e34b8?w=400',
        rating: 4.7,
        isAvailable: true,
        amenities: ['Vestiaires', 'Douches', 'Cours', 'Location matériel'],
      ),
    ];
  }
}
