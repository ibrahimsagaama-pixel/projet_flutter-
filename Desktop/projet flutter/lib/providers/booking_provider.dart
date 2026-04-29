import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../services/database_service.dart';

class BookingProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<Booking> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Booking> get bookings => _bookings;
  List<Booking> get upcomingBookings => _bookings
      .where((b) =>
          b.date.isAfter(DateTime.now()) && b.status != 'cancelled')
      .toList();
  List<Booking> get pastBookings => _bookings
      .where((b) =>
          b.date.isBefore(DateTime.now()) || b.status == 'cancelled')
      .toList();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBookings(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bookings = await _db.getBookingsByUser(userId);
    } catch (e) {
      _errorMessage = 'Erreur de chargement: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createBooking(Booking booking) async {
    _errorMessage = null;

    // Vérifier conflit (tous utilisateurs, pas seulement le courant)
    final hasConflict = await _db.hasConflict(
      booking.userId,
      booking.courtId,
      booking.date,
      booking.timeSlot,
    );

    if (hasConflict) {
      _errorMessage = 'Le créneau ${booking.timeSlot} est déjà réservé';
      notifyListeners();
      return false;
    }

    try {
      final id = await _db.insertBooking(booking);
      final newBooking = booking.copyWith(id: id);
      _bookings.insert(0, newBooking);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur lors de la réservation: $e';
      notifyListeners();
      return false;
    }
  }

  /// Retourne les créneaux déjà réservés pour un terrain/date (tous users)
  Future<Set<String>> getBookedSlots(String courtId, DateTime date) async {
    return await _db.getBookedSlots(courtId, date);
  }

  Future<bool> updateBooking(Booking booking) async {
    try {
      await _db.updateBooking(booking);
      final index = _bookings.indexWhere((b) => b.id == booking.id);
      if (index != -1) {
        _bookings[index] = booking;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Erreur de mise à jour: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelBooking(int bookingId) async {
    final index = _bookings.indexWhere((b) => b.id == bookingId);
    if (index == -1) return false;

    final updated = _bookings[index].copyWith(status: 'cancelled');
    return await updateBooking(updated);
  }

  Future<bool> deleteBooking(int bookingId) async {
    try {
      await _db.deleteBooking(bookingId);
      _bookings.removeWhere((b) => b.id == bookingId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Erreur de suppression: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
