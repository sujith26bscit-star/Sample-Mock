import 'dart:math';

abstract final class GeoUtils {
  static const double _earthRadiusKm = 6371.0;

  /// Calculates great-circle distance in kilometers using the Haversine formula.
  static double distanceKm({
    required double lat1,
    required double lng1,
    required double lat2,
    required double lng2,
  }) {
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final a = pow(sin(dLat / 2), 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            pow(sin(dLng / 2), 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final raw = _earthRadiusKm * c;
    return (raw * 10).round() / 10;
  }

  static double _toRadians(double degrees) => degrees * (pi / 180.0);
}
