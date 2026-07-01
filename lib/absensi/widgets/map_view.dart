import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapView extends StatelessWidget {
  const MapView({
    super.key,
    this.latitude,
    this.longitude,
    this.markerTitle = 'Lokasi',
    this.height = 220,
  });

  final double? latitude;
  final double? longitude;
  final String markerTitle;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasCoordinate = latitude != null && longitude != null;
    final position = LatLng(latitude ?? -6.200000, longitude ?? 106.816666);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: hasCoordinate
            ? GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: position,
                  zoom: 16,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('attendance-location'),
                    position: position,
                    infoWindow: InfoWindow(title: markerTitle),
                  ),
                },
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                child: Center(
                  child: Text(
                    'Koordinat belum tersedia',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
      ),
    );
  }
}
