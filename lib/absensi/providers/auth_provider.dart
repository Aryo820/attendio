import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../api/api_service.dart';
import '../models/training.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._apiService);

  final ApiService _apiService;

  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  List<Training> _trainings = [];
  List<Batch> _batches = [];

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Training> get trainings => _trainings;
  List<Batch> get batches => _batches;
  bool get isAuthenticated => _user != null;

  Future<bool> restoreSession() async {
    final token = await StorageService.getToken();
    if (token == null || token.isEmpty) {
      return false;
    }

    final cachedUser = await StorageService.getUserJson();
    if (cachedUser != null) {
      try {
        _user = User.fromJson(jsonDecode(cachedUser) as Map<String, dynamic>);
        notifyListeners();
      } catch (_) {
        debugPrint('Gagal membaca cache user.');
      }
    }

    try {
      _user = await _apiService.getProfile();
      await _persistUser(_user!);
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;

      // Token tidak valid / kedaluwarsa: sesi harus dianggap gagal agar tidak
      // masuk ke dashboard tanpa autentikasi. clearAuthData() sudah dijalankan
      // oleh layer API pada respons 401.
      if (error.statusCode == 401) {
        _user = null;
        notifyListeners();
        return false;
      }

      // Error lain (mis. jaringan): pertahankan cache user agar tetap bisa
      // dibuka secara offline.
      notifyListeners();
      return _user != null;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    return _authAction(
      () => _apiService.login(email: email, password: password),
    );
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required int batchId,
    required int trainingId,
    required String jenisKelamin,
  }) async {
    return _authAction(
      () => _apiService.register(
        name: name,
        email: email,
        password: password,
        batchId: batchId,
        trainingId: trainingId,
        jenisKelamin: jenisKelamin,
      ),
    );
  }

  Future<void> loadRegisterOptions() async {
    _setLoading(true);
    try {
      _trainings = await _apiService.getTrainings();
      _errorMessage = null;

      try {
        _batches = await _apiService.getBatches();
      } on ApiException {
        _batches = [];
        _errorMessage = 'Daftar batch tidak tersedia. Isi Batch ID manual.';
      }
    } on ApiException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _apiService.getProfile();
      await _persistUser(_user!);
      notifyListeners();
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({required String name, String? email}) async {
    _setLoading(true);
    try {
      _user = await _apiService.updateProfile(name: name, email: email);
      await _persistUser(_user!);
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await StorageService.clearAuthData();
    _user = null;
    notifyListeners();
  }

  Future<bool> _authAction(Future<AuthResult> Function() request) async {
    _setLoading(true);
    try {
      final result = await request();
      await StorageService.saveToken(result.token);
      _user = result.user;
      await _persistUser(result.user);
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _persistUser(User user) async {
    await Future.wait([
      StorageService.saveUserName(user.name),
      StorageService.saveUserJson(jsonEncode(user.toJson())),
    ]);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
