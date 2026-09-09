import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static const String _prefLatKey = 'user_cached_latitude';
  static const String _prefLonKey = 'user_cached_longitude';
  static const String _prefCityKey = 'user_cached_city_name';

  /// Mendapatkan lokasi tersimpan dari cache SharedPreferences secara instan (0ms)
  Future<UserLocationResult> getSavedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble(_prefLatKey);
      final lon = prefs.getDouble(_prefLonKey);
      final city = prefs.getString(_prefCityKey);

      if (lat != null && lon != null && city != null && city.isNotEmpty) {
        return UserLocationResult(
          latitude: lat,
          longitude: lon,
          cityName: city,
          isDefaultFallback: false,
        );
      }
    } catch (e) {
      debugPrint('[LocationService] Gagal membaca saved location: $e');
    }

    return const UserLocationResult(
      latitude: defaultLat,
      longitude: defaultLon,
      cityName: defaultCity,
      isDefaultFallback: true,
    );
  }

  /// Menyimpan lokasi ke SharedPreferences
  Future<void> saveLocation(UserLocationResult loc) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefLatKey, loc.latitude);
      await prefs.setDouble(_prefLonKey, loc.longitude);
      await prefs.setString(_prefCityKey, loc.cityName);
    } catch (e) {
      debugPrint('[LocationService] Gagal menyimpan location: $e');
    }
  }

  /// Mendapatkan lokasi terkini via GPS beserta nama kota (cepat, non-blocking fallback)
  Future<UserLocationResult> determinePosition({bool requestPermissionIfNeeded = true}) async {
    try {
      // 1. Cek apakah layanan lokasi aktif
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('[LocationService] GPS tidak aktif, menggunakan saved/default');
        return await getSavedLocation();
      }

      // 2. Cek dan minta izin lokasi
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (!requestPermissionIfNeeded) {
          return await getSavedLocation();
        }
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint('[LocationService] Izin lokasi ditolak, gunakan saved/default');
          return await getSavedLocation();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('[LocationService] Izin lokasi ditolak permanen, gunakan saved/default');
        return await getSavedLocation();
      }

      // 3. Ambil posisi GPS: coba lastKnownPosition terlebih dahulu (instan 0ms)
      Position? position = await Geolocator.getLastKnownPosition();

      // Jika belum ada posisi sebelumnya, ambil posisi realtime (timeout 4 detik)
      if (position == null) {
        try {
          position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 4),
            ),
          );
        } catch (_) {
          return await getSavedLocation();
        }
      }

      // 4. Reverse Geocoding ke nama kota/daerah
      String cityName = 'Koordinat (${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)})';
      try {
        final placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        ).timeout(const Duration(seconds: 3));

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
        debugPrint('[LocationService] Geocoding gagal / timeout: $geoError');
        // Fallback: gunakan saved city name jika koordinat berdekatan
        final saved = await getSavedLocation();
        if (!saved.isDefaultFallback) {
          cityName = saved.cityName;
        }
      }

      final result = UserLocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        cityName: cityName,
        isDefaultFallback: false,
      );

      // Simpan ke SharedPreferences
      await saveLocation(result);

      return result;
    } catch (e) {
      debugPrint('[LocationService] Error determinePosition: $e');
      return await getSavedLocation();
    }
  }
}
