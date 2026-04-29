import 'package:flutter/material.dart';
import '../models/weather.dart';

class WeatherCard extends StatelessWidget {
  final Weather? weather;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRefresh;
  final bool compact;

  const WeatherCard({
    super.key,
    this.weather,
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _getGradientColors(),
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(color: Colors.white),
              ),
            )
          : errorMessage != null
              ? _ErrorContent(
                  message: errorMessage!,
                  onRefresh: onRefresh,
                )
              : weather != null
                  ? _WeatherContent(
                      weather: weather!,
                      compact: compact,
                      onRefresh: onRefresh,
                    )
                  : const SizedBox.shrink(),
    );
  }

  List<Color> _getGradientColors() {
    if (weather == null) return [Colors.blueGrey, Colors.blueGrey.shade700];
    switch (weather!.main) {
      case 'Clear':
        return [const Color(0xFF1565C0), const Color(0xFF42A5F5)];
      case 'Clouds':
        return [Colors.blueGrey, Colors.blueGrey.shade400];
      case 'Rain':
      case 'Drizzle':
        return [const Color(0xFF37474F), const Color(0xFF546E7A)];
      case 'Thunderstorm':
        return [const Color(0xFF212121), const Color(0xFF424242)];
      case 'Snow':
        return [const Color(0xFF78909C), const Color(0xFFB0BEC5)];
      default:
        return [const Color(0xFF1565C0), const Color(0xFF42A5F5)];
    }
  }
}

class _WeatherContent extends StatelessWidget {
  final Weather weather;
  final bool compact;
  final VoidCallback? onRefresh;

  const _WeatherContent({
    required this.weather,
    required this.compact,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(
              weather.cityName,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const Spacer(),
            if (onRefresh != null)
              GestureDetector(
                onTap: onRefresh,
                child: const Icon(Icons.refresh, color: Colors.white70, size: 18),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.toStringAsFixed(0)}°C',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 32 : 42,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  weather.description.isNotEmpty
                      ? '${weather.description[0].toUpperCase()}${weather.description.substring(1)}'
                      : '',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
            const Spacer(),
            Image.network(
              weather.iconUrl,
              width: compact ? 50 : 70,
              height: compact ? 50 : 70,
              errorBuilder: (_, __, ___) => Icon(
                Icons.wb_sunny,
                color: Colors.white,
                size: compact ? 40 : 60,
              ),
            ),
          ],
        ),
        if (!compact) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              _WeatherDetail(
                icon: Icons.thermostat,
                label: 'Ressenti',
                value: '${weather.feelsLike.toStringAsFixed(0)}°C',
              ),
              const SizedBox(width: 16),
              _WeatherDetail(
                icon: Icons.water_drop,
                label: 'Humidité',
                value: '${weather.humidity}%',
              ),
              const SizedBox(width: 16),
              _WeatherDetail(
                icon: Icons.air,
                label: 'Vent',
                value: '${weather.windSpeed.toStringAsFixed(0)} m/s',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  weather.isGoodForOutdoor
                      ? Icons.check_circle
                      : Icons.warning,
                  color: weather.isGoodForOutdoor
                      ? Colors.greenAccent
                      : Colors.orangeAccent,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    weather.outdoorAdvice,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _WeatherDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _WeatherDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 14),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(color: Colors.white60, fontSize: 10)),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}

class _ErrorContent extends StatelessWidget {
  final String message;
  final VoidCallback? onRefresh;

  const _ErrorContent({required this.message, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.cloud_off, color: Colors.white70),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
        if (onRefresh != null)
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: onRefresh,
          ),
      ],
    );
  }
}
