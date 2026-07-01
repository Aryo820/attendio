class Absen {
  const Absen({
    this.id,
    required this.attendanceDate,
    this.checkInTime,
    this.checkOutTime,
    this.checkInLat,
    this.checkInLng,
    this.checkOutLat,
    this.checkOutLng,
    this.checkInAddress,
    this.checkOutAddress,
    this.checkInLocation,
    this.checkOutLocation,
    this.status,
    this.alasanIzin,
  });

  final int? id;
  final String attendanceDate;
  final String? checkInTime;
  final String? checkOutTime;
  final double? checkInLat;
  final double? checkInLng;
  final double? checkOutLat;
  final double? checkOutLng;
  final String? checkInAddress;
  final String? checkOutAddress;
  final String? checkInLocation;
  final String? checkOutLocation;
  final String? status;
  final String? alasanIzin;

  factory Absen.fromJson(Map<String, dynamic> json) {
    final checkInLocation = _asString(json['check_in_location']);
    final checkOutLocation = _asString(json['check_out_location']);
    final checkInParts = _latLngFromLocation(checkInLocation);
    final checkOutParts = _latLngFromLocation(checkOutLocation);

    return Absen(
      id: _asInt(json['id']),
      attendanceDate:
          _asString(json['attendance_date']) ??
          _dateOnly(_asString(json['check_in'])) ??
          '-',
      checkInTime: _timeOnly(
        _asString(json['check_in_time']) ?? _asString(json['check_in']),
      ),
      checkOutTime: _timeOnly(
        _asString(json['check_out_time']) ?? _asString(json['check_out']),
      ),
      checkInLat: _asDouble(json['check_in_lat']) ?? checkInParts?.lat,
      checkInLng: _asDouble(json['check_in_lng']) ?? checkInParts?.lng,
      checkOutLat: _asDouble(json['check_out_lat']) ?? checkOutParts?.lat,
      checkOutLng: _asDouble(json['check_out_lng']) ?? checkOutParts?.lng,
      checkInAddress: _asString(json['check_in_address']),
      checkOutAddress: _asString(json['check_out_address']),
      checkInLocation: checkInLocation,
      checkOutLocation: checkOutLocation,
      status: _asString(json['status']),
      alasanIzin: _asString(json['alasan_izin']),
    );
  }

  bool get hasCheckedIn => checkInTime != null && checkInTime!.isNotEmpty;
  bool get hasCheckedOut => checkOutTime != null && checkOutTime!.isNotEmpty;
  bool get isIzin => status?.toLowerCase() == 'izin';

  String get statusLabel {
    if (isIzin) return 'Izin';
    if (hasCheckedOut) return 'Sudah Absen Pulang';
    if (hasCheckedIn) return 'Sudah Absen Masuk';
    return 'Belum Absen';
  }

  ({double lat, double lng})? get firstCoordinate {
    if (checkInLat != null && checkInLng != null) {
      return (lat: checkInLat!, lng: checkInLng!);
    }
    if (checkOutLat != null && checkOutLng != null) {
      return (lat: checkOutLat!, lng: checkOutLng!);
    }
    return null;
  }
}

class AbsenStats {
  const AbsenStats({
    this.totalAbsen = 0,
    this.totalMasuk = 0,
    this.totalIzin = 0,
    this.totalTelat = 0,
    this.totalAlpha = 0,
    this.sudahAbsenHariIni = false,
  });

  final int totalAbsen;
  final int totalMasuk;
  final int totalIzin;
  final int totalTelat;
  final int totalAlpha;
  final bool sudahAbsenHariIni;

  factory AbsenStats.fromJson(Map<String, dynamic> json) {
    return AbsenStats(
      totalAbsen: _asInt(json['total_absen']) ?? 0,
      totalMasuk:
          _asInt(json['total_masuk']) ??
          _asInt(json['hadir']) ??
          _asInt(json['total_hadir']) ??
          0,
      totalIzin: _asInt(json['total_izin']) ?? _asInt(json['izin']) ?? 0,
      totalTelat: _asInt(json['total_telat']) ?? _asInt(json['telat']) ?? 0,
      totalAlpha: _asInt(json['total_alpha']) ?? _asInt(json['alpha']) ?? 0,
      sudahAbsenHariIni: json['sudah_absen_hari_ini'] == true,
    );
  }
}

int? _asInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

String? _asString(Object? value) {
  if (value == null) return null;
  final text = value.toString();
  return text.isEmpty ? null : text;
}

String? _dateOnly(String? value) {
  if (value == null || value.isEmpty) return null;
  return value.split(' ').first;
}

String? _timeOnly(String? value) {
  if (value == null || value.isEmpty) return null;
  if (!value.contains(' ')) return value;
  final parts = value.split(' ');
  if (parts.length < 2) return value;
  final timeParts = parts[1].split(':');
  if (timeParts.length >= 2) {
    return '${timeParts[0]}:${timeParts[1]}';
  }
  return parts[1];
}

({double lat, double lng})? _latLngFromLocation(String? value) {
  if (value == null || !value.contains(',')) return null;
  final parts = value.split(',');
  if (parts.length < 2) return null;
  final lat = double.tryParse(parts[0].trim());
  final lng = double.tryParse(parts[1].trim());
  if (lat == null || lng == null) return null;
  return (lat: lat, lng: lng);
}
