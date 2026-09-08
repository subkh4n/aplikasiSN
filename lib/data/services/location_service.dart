import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

class UserLocationResult {
  final double latitude;
  final double longitude;
  final String cityName;
  final bool isDefaultFallback;

  const UserLocationResult({
    required this.latitude,
    required this.longitude,
    required this.cityName,
    this.isDefaultFallback = false,
  });
}

class LocationService {
  // Lokasi default (Pasuruan, Jawa Timur - Homebase Suara Nabawiy)
  static const double defaultLat = -7.6469;
  static const double defaultLon = 112.8999;
  static const String defaultCity = 'Pasuruan, Jawa Timur';

  /// Mendapatkan lokasi terkini via GPS beserta nama kota
  Future<UserLocationResult> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // 1. Cek apakah layanan lokasi aktif
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[LocationService] GPS tidak aktif, menggunakan lokasi default');
        return const UserLocationResult(
          latitude: defaultLat,
          longitude: defaultLon,
          cityName: defaultCity,
          isDefaultFallback: true,
        );
      }

      // 2. Cek dan minta izin lokasi
      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[LocationService] Izin lokasi ditolak, gunakan default');
          return const UserLocationResult(
            latitude: defaultLat,
            longitude: defaultLon,
            cityName: defaultCity,
            isDefaultFallback: true,
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[LocationService] Izin lokasi ditolak permanen, gunakan default');
        return const UserLocationResult(
          latitude: defaultLat,
          longitude: defaultLon,
          cityName: defaultCity,
          isDefaultFallback: true,
        );
      }

      // 3. Ambil posisi GPS (timeout 8 detik agar responsif)
      Position position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );
      } catch (e) {
        // Fallback ke posisi terakhir jika timeout
        final lastPos = await Geolocator.getLastKnownPosition();
        if (lastPos != null) {
          position = lastPos;
        } else {
          return const UserLocationResult(
            latitude: defaultLat,
            longitude: defaultLon,
            cityName: defaultCity,
            isDefaultFallback: true,
          );
        }
      }

      // 4. Reverse Geocoding ke nama kota/daerah
      String cityName = 'Koordinat (${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)})';
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final subLocality = place.subLocality;
          final locality = place.locality;
          final subAdmin = place.subAdministrativeArea;

          if (subLocality != null && subLocality.isNotEmpty && locality != null && locality.isNotEmpty) {
            final kec = locality.toLowerCase().startsWith('kec') ? locality : 'Kec. $locality';
            cityName = '$subLocality, $kec';
          } else if (locality != null && locality.isNotEmpty) {
            final kec = locality.toLowerCase().startsWith('kec') ? locality : 'Kec. $locality';
            cityName = subAdmin != null && subAdmin.isNotEmpty ? '$kec, $subAdmin' : kec;
          } else if (subAdmin != null && subAdmin.isNotEmpty) {
            cityName = subAdmin;
          }
        }
      } catch (geoError) {
        debugPrint('[LocationService] Geocoding gagal: $geoError');
      }

      return UserLocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: cityName,
        isDefaultFallback: false,
      );
    } catch (e) {
      debugPrint('[LocationService] Error determinePosition: $e');
      return const UserLocationResult(
        latitude: defaultLat,
        longitude: defaultLon,
        cityName: defaultCity,
        isDefaultFallback: true,
      );
    }
  }
}
