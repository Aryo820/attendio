import 'package:equatable/equatable.dart';

/// Model data absensi. Field disatukan dari beberapa variasi response
/// (`check-in`, `check-out`, `today`, `history`, `delete`).
class AbsenModel extends Equatable {
  final int? id;
  final String? attendanceDate;
  final String? checkInTime;
  final String? checkOutTime;
  final String? checkInAddress;
  final String? checkOutAddress;
  final String? checkInLocation;
  final String? checkOutLocation;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final String? status; // masuk / izin
  final String? alasanIzin;

  const AbsenModel({
    this.id,
    this.attendanceDate,
    this.checkInTime,
    this.checkOutTime,
    this.checkInAddress,
    this.checkOutAddress,
    this.checkInLocation,
    this.checkOutLocation,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    this.status,
    this.alasanIzin,
  });

  bool get sudahCheckIn => checkInTime != null && checkInTime!.isNotEmpty;
  bool get sudahCheckOut => checkOutTime != null && checkOutTime!.isNotEmpty;
  bool get isIzin => status == 'izin';

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  factory AbsenModel.fromJson(Map<String, dynamic> json) {
    return AbsenModel(
      id: json['id'] as int?,
      attendanceDate: json['attendance_date'] as String?,
      // API kadang memakai `check_in_time`, kadang `check_in`.
      checkInTime: (json['check_in_time'] ?? json['check_in']) as String?,
      checkOutTime: (json['check_out_time'] ?? json['check_out']) as String?,
      checkInAddress: json['check_in_address'] as String?,
      checkOutAddress: json['check_out_address'] as String?,
      checkInLocation: json['check_in_location'] as String?,
      checkOutLocation: json['check_out_location'] as String?,
      checkInLat: _toDouble(json['check_in_lat']),
      checkInLng: _toDouble(json['check_in_lng']),
      checkOutLat: _toDouble(json['check_out_lat']),
      checkOutLng: _toDouble(json['check_out_lng']),
      status: json['status'] as String?,
      alasanIzin: json['alasan_izin'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, attendanceDate, checkInTime, checkOutTime, status];
}
