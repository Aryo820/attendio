import 'package:geolocator/geolocator.dart';

import '../services/location_service.dart';

class LocationHelper {
  LocationHelper._();

  static final LocationService _service = LocationService();

  static Future<Position> currentPosition() {
    return _service.getCurrentPosition();
  }

  static Future<String> addressFromCoordinates(
    double latitude,
    double longitude,
  ) {
    return _service.getAddress(latitude, longitude);
  }
}
