part of 'absen_cubit.dart';

enum LoadStatus { initial, loading, loaded, failure }

class AbsenState extends Equatable {
  final LoadStatus status;
  final AbsenModel? today;
  final AbsenStatsModel stats;
  final bool submitting;
  final String? error;

  const AbsenState({
    this.status = LoadStatus.initial,
    this.today,
    this.stats = AbsenStatsModel.empty,
    this.submitting = false,
    this.error,
  });

  AbsenState copyWith({
    LoadStatus? status,
    AbsenModel? today,
    bool clearToday = false,
    AbsenStatsModel? stats,
    bool? submitting,
    String? error,
  }) {
    return AbsenState(
      status: status ?? this.status,
      today: clearToday ? null : (today ?? this.today),
      stats: stats ?? this.stats,
      submitting: submitting ?? this.submitting,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, today, stats, submitting, error];
}
