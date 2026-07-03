import 'package:equatable/equatable.dart';

/// Statistik absensi sesuai response `/api/absen/stats`.
class AbsenStatsModel extends Equatable {
  final int totalAbsen;
  final int totalMasuk;
  final int totalIzin;
  final bool sudahAbsenHariIni;

  const AbsenStatsModel({
    required this.totalAbsen,
    required this.totalMasuk,
    required this.totalIzin,
    required this.sudahAbsenHariIni,
  });

  factory AbsenStatsModel.fromJson(Map<String, dynamic> json) {
    return AbsenStatsModel(
      totalAbsen: (json['total_absen'] ?? 0) as int,
      totalMasuk: (json['total_masuk'] ?? 0) as int,
      totalIzin: (json['total_izin'] ?? 0) as int,
      sudahAbsenHariIni: (json['sudah_absen_hari_ini'] ?? false) as bool,
    );
  }

  static const empty = AbsenStatsModel(
    totalAbsen: 0,
    totalMasuk: 0,
    totalIzin: 0,
    sudahAbsenHariIni: false,
  );

  @override
  List<Object?> get props =>
      [totalAbsen, totalMasuk, totalIzin, sudahAbsenHariIni];
}
