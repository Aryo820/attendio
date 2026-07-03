import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/location_helper.dart';
import '../../../data/models/absen_model.dart';
import '../../../data/models/absen_stats_model.dart';
import '../../../data/repositories/absen_repository.dart';

part 'absen_state.dart';

/// Hasil aksi absen untuk memberi feedback ke UI.
class AbsenActionResult {
  final bool success;
  final String message;
  AbsenActionResult(this.success, this.message);
}

/// Cubit dashboard absensi: memuat status hari ini + statistik,
/// serta menjalankan check-in / check-out.
class AbsenCubit extends Cubit<AbsenState> {
  final AbsenRepository _repo;
  final LocationHelper _location;

  AbsenCubit(this._repo, this._location) : super(const AbsenState());

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading, error: null));
    try {
      final now = DateTime.now();
      final today = await _repo.today();
      final stats = await _repo.stats(
        start: DateTime(now.year, 1, 1),
        end: DateTime(now.year, 12, 31),
      );
      emit(state.copyWith(
        status: LoadStatus.loaded,
        today: today,
        clearToday: today == null,
        stats: stats,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: e.message));
    } catch (e) {
      emit(state.copyWith(status: LoadStatus.failure, error: e.toString()));
    }
  }

  Future<AbsenActionResult> checkIn() async {
    return _submitLocationAction((loc, now) => _repo.checkIn(
          date: now,
          time: now,
          lat: loc.latitude,
          lng: loc.longitude,
          address: loc.address,
        ));
  }

  Future<AbsenActionResult> checkOut() async {
    return _submitLocationAction((loc, now) => _repo.checkOut(
          date: now,
          time: now,
          lat: loc.latitude,
          lng: loc.longitude,
          address: loc.address,
        ));
  }

  Future<AbsenActionResult> _submitLocationAction(
    Future<AbsenModel> Function(LocationResult loc, DateTime now) action,
  ) async {
    emit(state.copyWith(submitting: true, error: null));
    try {
      final loc = await _location.getCurrentLocation();
      await action(loc, DateTime.now());
      await load();
      emit(state.copyWith(submitting: false));
      return AbsenActionResult(true, 'Absen berhasil');
    } on ApiException catch (e) {
      emit(state.copyWith(submitting: false));
      return AbsenActionResult(false, e.message);
    } catch (e) {
      emit(state.copyWith(submitting: false));
      return AbsenActionResult(false, e.toString());
    }
  }
}
