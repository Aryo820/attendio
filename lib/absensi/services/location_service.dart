import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class LocationFailure implements Exception {
  const LocationFailure(this.message, {this.openSettings = false});

  final String message;
  final bool openSettings;

  @override
  String toString() => message;
}

class LocationService {
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationFailure(
        'GPS belum aktif. Aktifkan layanan lokasi terlebih dahulu.',
        openSettings: true,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationFailure('Izin lokasi ditolak.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure(
        'Izin lokasi ditolak permanen. Buka pengaturan aplikasi.',
        openSettings: true,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );

    // Tolak lokasi palsu (fake GPS / mock location) demi integritas data absensi.
    if (position.isMocked) {
      throw const LocationFailure(
        'Lokasi palsu terdeteksi. Nonaktifkan aplikasi fake GPS untuk absen.',
      );
    }

    return position;
  }

  Future<String> getAddress(double latitude, double longitude) async {
    try {
      final placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) {
        return '$latitude,$longitude';
      }

      final place = placemarks.first;
      final parts = [
        place.street,
        place.subLocality,
        place.locality,
        place.administrativeArea,
      ].where((item) => item != null && item.trim().isNotEmpty).join(', ');

      return parts.isEmpty ? '$latitude,$longitude' : parts;
    } catch (_) {
      return '$latitude,$longitude';
    }
  }
}
