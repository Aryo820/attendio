import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Cubit untuk login & register.
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;

  AuthCubit(this._repo) : super(const AuthState());

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final auth = await _repo.login(email: email, password: password);
      emit(state.copyWith(status: AuthStatus.success, user: auth.user));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.message));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String jenisKelamin,
    required int batchId,
    required int trainingId,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final auth = await _repo.register(
        name: name,
        email: email,
        password: password,
        jenisKelamin: jenisKelamin,
        batchId: batchId,
        trainingId: trainingId,
      );
      emit(state.copyWith(status: AuthStatus.success, user: auth.user));
    } on ApiException catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.message));
    } catch (e) {
      emit(state.copyWith(status: AuthStatus.failure, message: e.toString()));
    }
  }
}
