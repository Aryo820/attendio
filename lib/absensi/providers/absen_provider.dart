import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../api/api_service.dart';
import '../models/absen.dart';
import '../services/location_service.dart';

class AbsenProvider extends ChangeNotifier {
  AbsenProvider(this._apiService, this._locationService);

  final ApiService _apiService;
  final LocationService _locationService;

  bool _isLoading = false;
  String? _errorMessage;
  Absen? _todayAbsen;
  AbsenStats _stats = const AbsenStats();
  List<Absen> _history = [];
  Position? _position;
  String? _currentAddress;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Absen? get todayAbsen => _todayAbsen;
  AbsenStats get stats => _stats;
  List<Absen> get history => _history;
  Position? get position => _position;
  String? get currentAddress => _currentAddress;

  Future<void> loadDashboard() async {
    _setLoading(true);
    try {
      final now = DateTime.now();
      final yearStart = DateTime(now.year);
      final yearEnd = DateTime(now.year, 12, 31);

      final today = await _apiService.getTodayAbsen(now);
      final stats = await _apiService.getStats(start: yearStart, end: yearEnd);

      _todayAbsen = today;
      _stats = stats;
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> checkIn() async {
    return _attendanceAction((now, position, address) {
      return _apiService.checkIn(
        dateTime: now,
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );
    });
  }

  Future<String?> checkOut() async {
    return _attendanceAction((now, position, address) {
      return _apiService.checkOut(
        dateTime: now,
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );
    });
  }

  Future<void> loadHistory() async {
    _setLoading(true);
    try {
      _history = await _apiService.getHistory();
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> deleteAbsen(int id) async {
    _setLoading(true);
    try {
      final message = await _apiService.deleteAbsen(id);
      _history = _history.where((item) => item.id != id).toList();
      if (_todayAbsen?.id == id) {
        _todayAbsen = null;
      }
      _errorMessage = null;
      notifyListeners();
      return message;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCurrentLocation() async {
    try {
      _position = await _locationService.getCurrentPosition();
      _currentAddress = await _locationService.getAddress(
        _position!.latitude,
        _position!.longitude,
      );
      notifyListeners();
    } on LocationFailure catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      rethrow;
    }
  }

  Future<String?> _attendanceAction(
    Future<ApiResponse<Absen>> Function(
      DateTime now,
      Position position,
      String address,
    )
    action,
  ) async {
    _setLoading(true);
    try {
      final now = DateTime.now();
      final position = await _locationService.getCurrentPosition();
      final address = await _locationService.getAddress(
        position.latitude,
        position.longitude,
      );
      final result = await action(now, position, address);

      _position = position;
      _currentAddress = address;
      _todayAbsen = result.data;
      await loadDashboard();
      return result.message;
    } on LocationFailure catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
