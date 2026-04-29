# 🎾 Padel Booking — Application Flutter

Application mobile de réservation de terrains de padel avec météo en temps réel.

## Fonctionnalités

- **Authentification** : Inscription / Connexion avec hash SHA-256 + token persistant (SharedPreferences)
- **Terrains** : Liste depuis MockAPI REST avec filtre indoor/outdoor
- **Météo** : OpenWeatherMap en temps réel avec conseil pour les terrains extérieurs
- **Réservations** : CRUD complet via SQLite (créer, annuler, supprimer)
- **Dashboard** : Vue d'ensemble avec prochaines réservations et terrains disponibles

## Architecture

```
lib/
├── main.dart
├── models/          # User, Court, Booking, Weather
├── services/        # DatabaseService, AuthService, CourtService, WeatherService
├── providers/       # AuthProvider, CourtProvider, BookingProvider, WeatherProvider
├── screens/
│   ├── auth/        # LoginScreen, RegisterScreen
│   ├── home/        # HomeScreen (nav), DashboardScreen
│   ├── courts/      # CourtsScreen, CourtDetailScreen
│   ├── bookings/    # BookingsScreen
│   └── profile/     # ProfileScreen
└── widgets/         # WeatherCard, CourtCard, BookingCard
```

## Configuration

### 1. Clé API OpenWeatherMap
Dans `lib/services/weather_service.dart`, remplace :
```dart
static const String _apiKey = 'YOUR_OPENWEATHERMAP_API_KEY';
```
Obtiens une clé gratuite sur https://openweathermap.org/api

### 2. MockAPI (terrains)
Dans `lib/services/court_service.dart`, remplace l'URL par ton endpoint MockAPI :
```dart
static const String _baseUrl = 'https://TON_ID.mockapi.io/api/v1';
```

**Structure JSON attendue pour les terrains :**
```json
{
  "id": "1",
  "name": "Terrain Central",
  "location": "Paris 15e",
  "type": "indoor",
  "pricePerHour": 25,
  "imageUrl": "https://...",
  "rating": 4.8,
  "isAvailable": true,
  "amenities": ["Vestiaires", "Parking"]
}
```

> Si MockAPI est indisponible, l'app utilise automatiquement des données de démo.

## Installation

```bash
flutter pub get
flutter run
```

## Dépendances

| Package | Usage |
|---------|-------|
| `provider` | State management |
| `sqflite` | Base de données SQLite locale |
| `http` | Appels REST (MockAPI + OpenWeatherMap) |
| `shared_preferences` | Persistance du token d'auth |
| `crypto` | Hash SHA-256 des mots de passe |
| `intl` | Formatage des dates en français |

## Utilisation

1. **Inscription** : Crée un compte avec nom, email, mot de passe
2. **Dashboard** : Vois la météo et les terrains disponibles
3. **Terrains** : Filtre par type, consulte les détails, réserve un créneau
4. **Réservations** : Gère tes réservations (annuler, supprimer) via appui long
5. **Profil** : Change la ville pour la météo, déconnexion
