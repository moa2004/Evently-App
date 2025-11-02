import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationUtils {
  const LocationUtils._();

  static final RegExp _coordinatePattern = RegExp(
    r'^\s*-?\d+(\.\d+)?\s*,\s*-?\d+(\.\d+)?\s*$',
  );

  static bool looksLikeCoordinate(String? value) {
    if (value == null) return false;
    return _coordinatePattern.hasMatch(value.trim());
  }

  static Future<String?> resolveReadableLocation(LatLng position) async {
    try {
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return null;
      final Placemark placemark = placemarks.first;

      final components = <String>[];
      void addIfValid(String? value) {
        if (value != null && value.trim().isNotEmpty) {
          components.add(value.trim());
        }
      }

      addIfValid(placemark.locality);
      if (components.isEmpty) {
        addIfValid(placemark.subAdministrativeArea);
      }
      addIfValid(placemark.administrativeArea);
      addIfValid(placemark.country);

      if (components.isEmpty) {
        addIfValid(placemark.name);
      }

      final result = components.join(', ');
      return result.isEmpty ? null : result;
    } catch (_) {
      return null;
    }
  }

  static String coordinateFallback(LatLng position, {int fraction = 4}) {
    return '${position.latitude.toStringAsFixed(fraction)}, '
        '${position.longitude.toStringAsFixed(fraction)}';
  }
}
