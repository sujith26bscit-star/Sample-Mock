import 'package:geolocator/geolocator.dart';

class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.isFromGps = false,
  });

  final double latitude;
  final double longitude;
  final String label;
  final bool isFromGps;
}

class LocationLookupResult {
  const LocationLookupResult({
    this.location,
    this.message,
    required this.succeeded,
  });

  final LocationSnapshot? location;
  final String? message;
  final bool succeeded;
}

abstract class LocationService {
  Future<LocationLookupResult> getCurrentLocation();
}

class GeolocatorLocationService implements LocationService {
  const GeolocatorLocationService();

  static const LocationSnapshot defaultLocation = LocationSnapshot(
    latitude: 37.7749,
    longitude: -122.4194,
    label: 'Downtown',
  );

  static const List<LocationSnapshot> neighborhoodPresets = [
    LocationSnapshot(
      latitude: 37.7749,
      longitude: -122.4194,
      label: 'Downtown',
    ),
    LocationSnapshot(
      latitude: 37.7685,
      longitude: -122.4310,
      label: 'Midtown',
    ),
    LocationSnapshot(
      latitude: 37.7590,
      longitude: -122.3920,
      label: 'Harborview',
    ),
    LocationSnapshot(
      latitude: 37.7950,
      longitude: -122.4100,
      label: 'Northside',
    ),
    LocationSnapshot(
      latitude: 37.7790,
      longitude: -122.3820,
      label: 'Eastside',
    ),
    LocationSnapshot(
      latitude: 37.7620,
      longitude: -122.4630,
      label: 'Westgate',
    ),
  ];

  @override
  Future<LocationLookupResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationLookupResult(
          succeeded: false,
          message:
              'Location services are disabled. Turn on GPS or pick a neighborhood manually.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationLookupResult(
          succeeded: false,
          message:
              'Location permission denied. Choose a neighborhood below to filter nearby shops.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationLookupResult(
        succeeded: true,
        location: LocationSnapshot(
          latitude: position.latitude,
          longitude: position.longitude,
          label: 'Current GPS Location',
          isFromGps: true,
        ),
        message: 'Distances updated from your current GPS location.',
      );
    } catch (_) {
      return const LocationLookupResult(
        succeeded: false,
        message:
            'Could not detect GPS right now. Pick a neighborhood to browse nearby shops.',
      );
    }
  }
}
