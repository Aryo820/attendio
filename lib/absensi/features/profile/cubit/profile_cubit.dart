import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/profile_repository.dart';

part 'profile_state.dart';

/// Hasil aksi profil untuk feedback UI.
class ProfileActionResult {
  final bool success;
  final String message;
  ProfileActionResult(this.success, this.message);
}

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository _repo;

  ProfileCubit(this._repo) : super(const ProfileState());

  Future<void> load() async {
    emit(state.copyWith(status: ProfileStatus.loading, error: null));
    try {
      final user = await _repo.getProfile();
      emit(state.copyWith(status: ProfileStatus.loaded, user: user));
    } on ApiException catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, error: e.message));
    } catch (e) {
      emit(state.copyWith(status: ProfileStatus.failure, error: e.toString()));
    }
  }

  Future<ProfileActionResult> updateName(String name) async {
    emit(state.copyWith(saving: true, error: null));
    try {
      final user = await _repo.updateName(name);
      emit(state.copyWith(saving: false, user: user));
      return ProfileActionResult(true, 'Profil berhasil diperbarui');
    } on ApiException catch (e) {
      emit(state.copyWith(saving: false));
      return ProfileActionResult(false, e.message);
    } catch (e) {
      emit(state.copyWith(saving: false));
      return ProfileActionResult(false, e.toString());
    }
  }

  Future<ProfileActionResult> updatePhoto(String base64Photo) async {
    emit(state.copyWith(saving: true, error: null));
    try {
      await _repo.updatePhoto(base64Photo);
      // Muat ulang agar URL foto terbaru terambil.
      await load();
      emit(state.copyWith(saving: false));
      return ProfileActionResult(true, 'Foto profil berhasil diperbarui');
    } on ApiException catch (e) {
      emit(state.copyWith(saving: false));
      return ProfileActionResult(false, e.message);
    } catch (e) {
      emit(state.copyWith(saving: false));
      return ProfileActionResult(false, e.toString());
    }
  }
}
