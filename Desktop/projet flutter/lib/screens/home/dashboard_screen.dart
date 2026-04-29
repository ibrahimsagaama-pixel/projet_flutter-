import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/weather_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/court_provider.dart';
import '../../widgets/weather_card.dart';
import '../../widgets/court_card.dart';
import '../../widgets/booking_card.dart';

class DashboardScreen extends StatelessWidget {
  /// Callback pour changer l'onglet depuis le HomeScreen
  final void Function(int index)? onNavigate;

  const DashboardScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final weather = context.watch<WeatherProvider>();
    final bookings = context.watch<BookingProvider>();
    final courts = context.watch<CourtProvider>();

    final upcoming = bookings.upcomingBookings.take(2).toList();
    final availableCourts =
        courts.allCourts.where((c) => c.isAvailable).take(3).toList();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bonjour, ${auth.currentUser?.name.split(' ').first ?? ''} 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('EEEE d MMMM yyyy', 'fr_FR')
                              .format(DateTime.now()),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Météo
                WeatherCard(
                  weather: weather.weather,
                  isLoading: weather.isLoading,
                  errorMessage: weather.errorMessage,
                  onRefresh: () => context.read<WeatherProvider>().loadWeather(),
                ),
                const SizedBox(height: 20),

                // Prochaines réservations
                if (upcoming.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Prochaines réservations',
                    onSeeAll: () => onNavigate?.call(2), // onglet Réservations
                  ),
                  const SizedBox(height: 12),
                  ...upcoming.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: BookingCard(booking: b, compact: true),
                      )),
                  const SizedBox(height: 20),
                ],

                // Terrains disponibles
                _SectionHeader(
                  title: 'Terrains disponibles',
                  onSeeAll: () => onNavigate?.call(1), // onglet Terrains
                ),
                const SizedBox(height: 12),
                if (courts.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (availableCourts.isEmpty)
                  const Center(child: Text('Aucun terrain disponible'))
                else
                  ...availableCourts.map((c) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CourtCard(court: c),
                      )),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('Voir tout'),
          ),
      ],
    );
  }
}
