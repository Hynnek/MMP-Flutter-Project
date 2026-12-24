import 'dart:math' as math;

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class UserLocation {
  final double latitude;
  final double longitude;
  final String label;
  final bool isFallback;

  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.label,
    this.isFallback = false,
  });

  static const UserLocation surabayaDefault = UserLocation(
    latitude: -7.2575,
    longitude: 112.7521,
    label: 'Surabaya, Jawa Timur',
    isFallback: true,
  );
}

class LocationService {
  Future<UserLocation> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return UserLocation.surabayaDefault;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return UserLocation.surabayaDefault;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );

      String label = UserLocation.surabayaDefault.label;
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final city = (place.subAdministrativeArea?.isNotEmpty ?? false)
              ? place.subAdministrativeArea!
              : (place.locality ?? 'Surabaya');
          final province = (place.administrativeArea?.isNotEmpty ?? false)
              ? place.administrativeArea!
              : 'Jawa Timur';
          final cleanedCity = city.replaceFirst(RegExp(r'^Kota\s+'), '');
          label = '$cleanedCity, $province';
        }
      } catch (_) {
        label = 'Lokasi Terkini';
      }

      return UserLocation(
        latitude: position.latitude,
        longitude: position.longitude,
        label: label,
        isFallback: false,
      );
    } catch (_) {
      return UserLocation.surabayaDefault;
    }
  }

  static double calculateDistanceKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(endLatitude - startLatitude);
    final dLon = _degToRad(endLongitude - startLongitude);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(startLatitude)) *
            math.cos(_degToRad(endLatitude)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    final raw = earthRadiusKm * c;
    return double.parse(raw.toStringAsFixed(1));
  }

  static double _degToRad(double degrees) => degrees * (math.pi / 180.0);
}
