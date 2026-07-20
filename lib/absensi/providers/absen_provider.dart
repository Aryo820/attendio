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

  void reset() {
    _todayAbsen = null;
    _stats = const AbsenStats();
    _history = [];
    _position = null;
    _currentAddress = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadDashboard() async {
    _setLoading(true);
    try {
      final now = DateTime.now();
      final yearStart = DateTime(now.year);
      final yearEnd = DateTime(now.year, 12, 31);

      final today = await _apiService.getTodayAbsen(now);
      final stats = await _apiService.getStats(start: yearStart, end: yearEnd);

      // Jangan timpa data absen yang baru saja tercatat dengan null bila server
      // belum sempat meng-commit (mencegah tombol Check In aktif kembali dan
      // memicu absen ganda). Bila server mengembalikan null, hanya pertahankan
      // data lokal apabila memang milik tanggal hari ini.
      final todayKey = _dateKey(now);
      if (today != null) {
        _todayAbsen = today;
      } else if (_todayAbsen?.attendanceDate != todayKey) {
        _todayAbsen = null;
      }
      _stats = stats;
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> checkIn() async {
    // Guard duplikat: cegah check-in bila hari ini sudah tercatat absen/izin.
    if ((_todayAbsen?.hasCheckedIn ?? false) ||
        (_todayAbsen?.isIzin ?? false) ||
        _stats.sudahAbsenHariIni) {
      _errorMessage = 'Anda sudah melakukan absen hari ini.';
      notifyListeners();
      return null;
    }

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

  Future<String?> submitIzin({required String reason}) async {
    _setLoading(true);
    try {
      final result = await _apiService.submitIzin(
        date: DateTime.now(),
        reason: reason,
      );
      _todayAbsen = result.data;
      _errorMessage = null;
      await loadDashboard();
      return result.message;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return null;
    } finally {
      _setLoading(false);
    }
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

  // Format tanggal 'yyyy-MM-dd' agar selaras dengan attendance_date dari server.
  String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
