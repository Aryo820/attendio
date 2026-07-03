part of 'profile_cubit.dart';

enum ProfileStatus { initial, loading, loaded, failure }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final UserModel? user;
  final bool saving;
  final String? error;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.user,
    this.saving = false,
    this.error,
  });

  ProfileState copyWith({
    ProfileStatus? status,
    UserModel? user,
    bool? saving,
    String? error,
  }) {
    return ProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      saving: saving ?? this.saving,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, user, saving, error];
}
