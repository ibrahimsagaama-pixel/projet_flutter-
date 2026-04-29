class Weather {
  final String cityName;
  final double temperature;
  final double feelsLike;
  final String description;
  final String iconCode;
  final int humidity;
  final double windSpeed;
  final String main; // Clear, Clouds, Rain, etc.

  Weather({
    required this.cityName,
    required this.temperature,
    required this.feelsLike,
    required this.description,
    required this.iconCode,
    required this.humidity,
    required this.windSpeed,
    required this.main,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List<dynamic>).first as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return Weather(
      cityName: json['name'] as String? ?? '',
      temperature: (main['temp'] as num).toDouble() - 273.15,
      feelsLike: (main['feels_like'] as num).toDouble() - 273.15,
      description: weather['description'] as String? ?? '',
      iconCode: weather['icon'] as String? ?? '',
      humidity: main['humidity'] as int? ?? 0,
      windSpeed: (wind['speed'] as num?)?.toDouble() ?? 0.0,
      main: weather['main'] as String? ?? '',
    );
  }

  String get iconUrl => 'https://openweathermap.org/img/wn/$iconCode@2x.png';

  bool get isGoodForOutdoor {
    return main != 'Rain' &&
        main != 'Thunderstorm' &&
        main != 'Snow' &&
        windSpeed < 10;
  }

  String get outdoorAdvice {
    if (main == 'Rain' || main == 'Thunderstorm') {
      return 'Conditions défavorables pour jouer en extérieur';
    } else if (main == 'Snow') {
      return 'Neige prévue, préférez un terrain couvert';
    } else if (windSpeed >= 10) {
      return 'Vent fort, conditions difficiles en extérieur';
    } else if (main == 'Clear') {
      return 'Conditions idéales pour jouer en extérieur !';
    } else {
      return 'Conditions acceptables pour jouer en extérieur';
    }
  }
}
