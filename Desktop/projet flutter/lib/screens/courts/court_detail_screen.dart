import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/court.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/weather_provider.dart';
import '../../models/booking.dart';
import '../../widgets/weather_card.dart';

class CourtDetailScreen extends StatefulWidget {
  final Court court;

  const CourtDetailScreen({super.key, required this.court});

  @override
  State<CourtDetailScreen> createState() => _CourtDetailScreenState();
}

class _CourtDetailScreenState extends State<CourtDetailScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  // Multi-sélection de créneaux
  final Set<String> _selectedTimeSlots = {};

  final List<String> _timeSlots = [
    '08:00 - 09:00',
    '09:00 - 10:00',
    '10:00 - 11:00',
    '11:00 - 12:00',
    '14:00 - 15:00',
    '15:00 - 16:00',
    '16:00 - 17:00',
    '17:00 - 18:00',
    '18:00 - 19:00',
    '19:00 - 20:00',
    '20:00 - 21:00',
  ];

  // Créneaux déjà réservés pour ce terrain/date
  Set<String> _bookedSlots = {};

  @override
  void initState() {
    super.initState();
    _loadBookedSlots();
  }

  Future<void> _loadBookedSlots() async {
    final booked = await context
        .read<BookingProvider>()
        .getBookedSlots(widget.court.id, _selectedDate);
    setState(() => _bookedSlots = booked);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedTimeSlots.clear();
      });
      _loadBookedSlots();
    }
  }

  double get _totalPrice =>
      widget.court.pricePerHour * _selectedTimeSlots.length;

  Future<void> _confirmBooking() async {
    if (_selectedTimeSlots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner au moins un créneau'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final bookingProvider = context.read<BookingProvider>();

    // Trier les créneaux sélectionnés
    final sortedSlots = _selectedTimeSlots.toList()..sort();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la réservation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(label: 'Terrain', value: widget.court.name),
            _InfoRow(
              label: 'Date',
              value: DateFormat('dd/MM/yyyy').format(_selectedDate),
            ),
            _InfoRow(
              label: 'Créneaux (${sortedSlots.length})',
              value: '',
            ),
            ...sortedSlots.map((s) => Padding(
                  padding: const EdgeInsets.only(left: 12, top: 2),
                  child: Text('• $s',
                      style: const TextStyle(fontSize: 13)),
                )),
            const SizedBox(height: 8),
            _InfoRow(
              label: 'Total',
              value: '${_totalPrice.toStringAsFixed(0)} DA',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Créer une réservation par créneau
    bool allSuccess = true;
    for (final slot in sortedSlots) {
      final booking = Booking(
        userId: auth.currentUser!.id!,
        courtId: widget.court.id,
        courtName: widget.court.name,
        date: _selectedDate,
        timeSlot: slot,
        totalPrice: widget.court.pricePerHour,
      );
      final success = await bookingProvider.createBooking(booking);
      if (!success) {
        allSuccess = false;
      }
    }

    if (!mounted) return;

    if (allSuccess) {
      // Dialog de succès
      await showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle,
                  color: Color(0xFF2E7D32), size: 64),
              const SizedBox(height: 16),
              const Text(
                'Réservation réussie !',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '${sortedSlots.length} créneau${sortedSlots.length > 1 ? 'x' : ''} réservé${sortedSlots.length > 1 ? 's' : ''} pour ${widget.court.name}',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                'Total : ${_totalPrice.toStringAsFixed(0)} DA',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                    fontSize: 16),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              bookingProvider.errorMessage ?? 'Certains créneaux sont déjà réservés'),
          backgroundColor: Colors.red,
        ),
      );
      // Recharger les créneaux occupés
      _loadBookedSlots();
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.court.name),
              background: widget.court.imageUrl.isNotEmpty
                  ? Image.network(
                      widget.court.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF2E7D32),
                        child: const Icon(Icons.sports_tennis,
                            size: 80, color: Colors.white),
                      ),
                    )
                  : Container(
                      color: const Color(0xFF2E7D32),
                      child: const Icon(Icons.sports_tennis,
                          size: 80, color: Colors.white),
                    ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Localisation + type
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.grey, size: 18),
                    const SizedBox(width: 4),
                    Text(widget.court.location,
                        style: TextStyle(color: Colors.grey[600])),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.court.isOutdoor
                            ? Colors.orange[100]
                            : Colors.blue[100],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.court.isOutdoor
                                ? Icons.wb_sunny
                                : Icons.home,
                            size: 14,
                            color: widget.court.isOutdoor
                                ? Colors.orange[700]
                                : Colors.blue[700],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.court.isOutdoor ? 'Extérieur' : 'Couvert',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.court.isOutdoor
                                  ? Colors.orange[700]
                                  : Colors.blue[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(widget.court.rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text(
                      '${widget.court.pricePerHour.toStringAsFixed(0)} DA/h',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Équipements
                if (widget.court.amenities.isNotEmpty) ...[
                  const Text('Équipements',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.court.amenities
                        .map((a) => Chip(
                              label: Text(a,
                                  style: const TextStyle(fontSize: 12)),
                              backgroundColor: Colors.grey[100],
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Météo pour terrains extérieurs
                if (widget.court.isOutdoor) ...[
                  const Text('Météo actuelle',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  WeatherCard(
                    weather: weather.weather,
                    isLoading: weather.isLoading,
                    errorMessage: weather.errorMessage,
                    onRefresh: () =>
                        context.read<WeatherProvider>().loadWeather(),
                    compact: true,
                  ),
                  const SizedBox(height: 16),
                ],

                // Sélection de date
                const Text('Choisir une date',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            color: Color(0xFF2E7D32)),
                        const SizedBox(width: 12),
                        Text(
                          DateFormat('EEEE d MMMM yyyy', 'fr_FR')
                              .format(_selectedDate),
                          style: const TextStyle(fontSize: 15),
                        ),
                        const Spacer(),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Sélection des créneaux (multi)
                Row(
                  children: [
                    const Text('Choisir les créneaux',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    if (_selectedTimeSlots.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_selectedTimeSlots.length} sélectionné${_selectedTimeSlots.length > 1 ? 's' : ''}',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Appuyez sur plusieurs créneaux pour les sélectionner',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                const SizedBox(height: 10),

                // Légende
                Row(
                  children: [
                    _LegendDot(color: const Color(0xFF2E7D32), label: 'Sélectionné'),
                    const SizedBox(width: 16),
                    _LegendDot(color: Colors.red[100]!, label: 'Déjà réservé'),
                    const SizedBox(width: 16),
                    _LegendDot(color: Colors.white, label: 'Disponible', border: true),
                  ],
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _timeSlots.map((slot) {
                    final isSelected = _selectedTimeSlots.contains(slot);
                    final isBooked = _bookedSlots.contains(slot);

                    return GestureDetector(
                      onTap: isBooked
                          ? null
                          : () {
                              setState(() {
                                if (isSelected) {
                                  _selectedTimeSlots.remove(slot);
                                } else {
                                  _selectedTimeSlots.add(slot);
                                }
                              });
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isBooked
                              ? Colors.red[100]
                              : isSelected
                                  ? const Color(0xFF2E7D32)
                                  : Colors.white,
                          border: Border.all(
                            color: isBooked
                                ? Colors.red[300]!
                                : isSelected
                                    ? const Color(0xFF2E7D32)
                                    : Colors.grey[300]!,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isBooked)
                              const Icon(Icons.lock,
                                  size: 12, color: Colors.red),
                            if (isBooked) const SizedBox(width: 4),
                            Text(
                              slot,
                              style: TextStyle(
                                color: isBooked
                                    ? Colors.red[700]
                                    : isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                // Récap prix
                if (_selectedTimeSlots.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E7D32).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFF2E7D32).withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedTimeSlots.length} créneau${_selectedTimeSlots.length > 1 ? 'x' : ''} × ${widget.court.pricePerHour.toStringAsFixed(0)} DA',
                          style: TextStyle(color: Colors.grey[700]),
                        ),
                        Text(
                          '${_totalPrice.toStringAsFixed(0)} DA',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.court.isAvailable
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: _confirmBooking,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: Text(
                    _selectedTimeSlots.isEmpty
                        ? 'Réserver ce terrain'
                        : 'Réserver ${_selectedTimeSlots.length} créneau${_selectedTimeSlots.length > 1 ? 'x' : ''} — ${_totalPrice.toStringAsFixed(0)} DA',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
              ),
            )
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('Terrain indisponible',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool border;

  const _LegendDot(
      {required this.color, required this.label, this.border = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: border ? Border.all(color: Colors.grey[300]!) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
      ],
    );
  }
}
