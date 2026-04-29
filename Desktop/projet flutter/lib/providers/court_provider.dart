import 'package:flutter/foundation.dart';
import '../models/court.dart';
import '../services/court_service.dart';

class CourtProvider extends ChangeNotifier {
  final CourtService _courtService = CourtService();

  List<Court> _courts = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _filterType = 'all'; // 'all', 'indoor', 'outdoor'

  List<Court> get courts {
    if (_filterType == 'all') return _courts;
    return _courts.where((c) => c.type == _filterType).toList();
  }

  List<Court> get allCourts => _courts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filterType => _filterType;

  Future<void> loadCourts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _courts = await _courtService.getCourts();
    } catch (e) {
      _errorMessage = 'Erreur de chargement: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  void setFilter(String type) {
    _filterType = type;
    notifyListeners();
  }

  Court? getCourtById(String id) {
    try {
      return _courts.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
