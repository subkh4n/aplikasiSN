import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_schedule.dart';
import '../services/digital_falak_service.dart';

class PrayerRepositoryResult {
  final PrayerSchedule schedule;
  final bool isFromCache;
  final String? errorMessage;

  const PrayerRepositoryResult({
    required this.schedule,
    required this.isFromCache,
    this.errorMessage,
  });
}

class PrayerRepository {
  final DigitalFalakApiService _apiService;
  static const String _lastCacheKey = 'jadwal_sholat_last';
  static const String _notifSettingsKey = 'prayer_notification_settings';

  PrayerRepository({DigitalFalakApiService? apiService})
      : _apiService = apiService ?? DigitalFalakApiService();

  final Map<String, PrayerSchedule> _memCache = {};

  /// Membuat cache key dinamis per hari dan koordinat
  String _getCacheKey(DateTime date, {double? latitude, double? longitude}) {
    if (latitude != null && longitude != null) {
      final latStr = latitude.toStringAsFixed(2);
      final lonStr = longitude.toStringAsFixed(2);
      return 'jadwal_sholat_${latStr}_${lonStr}_${date.year}_${date.month}_${date.day}';
    }
    return 'jadwal_sholat_${date.day}_${date.month}';
  }

  /// Cek dan ambil data jadwal sholat dari cache (memori atau SharedPreferences)
  Future<PrayerSchedule?> getCachedSchedule({
    required double latitude,
    required double longitude,
    required String cityName,
    required DateTime date,
  }) async {
    final key = _getCacheKey(date, latitude: latitude, longitude: longitude);
    if (_memCache.containsKey(key)) {
      return _memCache[key];
    }
    final legacyKey = _getCacheKey(date);
    if (_memCache.containsKey(legacyKey)) {
      return _memCache[legacyKey];
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(key) ?? prefs.getString(legacyKey);
      if (jsonStr != null) {
        final Map<String, dynamic> json = jsonDecode(jsonStr);
        final schedule = PrayerSchedule.fromJson(json).copyWith(
          cityName: cityName,
          latitude: latitude,
          longitude: longitude,
        );
        _memCache[key] = schedule;
        return schedule;
      }
    } catch (e) {
      debugPrint('[PrayerRepository] Gagal parse cache: $e');
    }
    return null;
  }

  /// Melakukan prefetch jadwal sholat di latar belakang agar navigasi tanggal instan
  Future<void> prefetchSchedule({
    required double latitude,
    required double longitude,
    required String cityName,
    required DateTime date,
  }) async {
    final key = _getCacheKey(date, latitude: latitude, longitude: longitude);
    if (_memCache.containsKey(key)) return;

    try {
      final cached = await getCachedSchedule(
        latitude: latitude,
        longitude: longitude,
        cityName: cityName,
        date: date,
      );
      if (cached != null) return;

      final networkSchedule = await _apiService.getPrayerSchedule(
        latitude: latitude,
        longitude: longitude,
        date: date,
        cityName: cityName,
      );

      final scheduleWithMeta = networkSchedule.copyWith(
        cityName: cityName,
        latitude: latitude,
        longitude: longitude,
        cachedAt: DateTime.now(),
      );

      _memCache[key] = scheduleWithMeta;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, jsonEncode(scheduleWithMeta.toJson()));
      debugPrint('[PrayerRepository] Prefetched date ${date.day}/${date.month}');
    } catch (e) {
      debugPrint('[PrayerRepository] Prefetch silent error: $e');
    }
  }

  /// Mengambil data jadwal sholat dengan strategi Offline-First
  Future<PrayerRepositoryResult> getPrayerSchedule({
    required double latitude,
    required double longitude,
    required String cityName,
    DateTime? date,
    bool forceRefresh = false,
  }) async {
    final targetDate = date ?? DateTime.now();
    final key = _getCacheKey(targetDate, latitude: latitude, longitude: longitude);
    final legacyKey = _getCacheKey(targetDate);

    // 1. Jika tidak dipaksa refresh, coba periksa cache memori & disk
    if (!forceRefresh) {
      final cachedSchedule = await getCachedSchedule(
        latitude: latitude,
        longitude: longitude,
        cityName: cityName,
        date: targetDate,
      );
      if (cachedSchedule != null) {
        debugPrint('[PrayerRepository] Loaded from cache: $key');
        return PrayerRepositoryResult(
          schedule: cachedSchedule,
          isFromCache: true,
        );
      }
    }

    // 2. Jika online / butuh data baru, ambil dari API Digital Falak
    final prefs = await SharedPreferences.getInstance();
    try {
      final networkSchedule = await _apiService.getPrayerSchedule(
        latitude: latitude,
        longitude: longitude,
        date: targetDate,
        cityName: cityName,
      );

      // Simpan ke SharedPreferences dan memCache
      final scheduleWithMeta = networkSchedule.copyWith(
        cityName: cityName,
        latitude: latitude,
        longitude: longitude,
        cachedAt: DateTime.now(),
      );

      _memCache[key] = scheduleWithMeta;
      final jsonString = jsonEncode(scheduleWithMeta.toJson());
      await prefs.setString(key, jsonString);
      await prefs.setString(legacyKey, jsonString);
      await prefs.setString(_lastCacheKey, jsonString);

      debugPrint('[PrayerRepository] Saved to cache key: $key');

      return PrayerRepositoryResult(
        schedule: scheduleWithMeta,
        isFromCache: false,
      );
    } catch (apiError) {
      debugPrint('[PrayerRepository] API call failed: $apiError. Fallback to cache.');

      // 3. Fallback Offline: cari cache hari ini, jika belum ada cari cache terakhir
      final cachedJsonString = prefs.getString(key) ??
          prefs.getString(legacyKey) ??
          prefs.getString(_lastCacheKey);

      if (cachedJsonString != null) {
        try {
          final Map<String, dynamic> json = jsonDecode(cachedJsonString);
          final fallbackSchedule = PrayerSchedule.fromJson(json).copyWith(
            cityName: cityName,
          );
          _memCache[key] = fallbackSchedule;
          return PrayerRepositoryResult(
            schedule: fallbackSchedule,
            isFromCache: true,
            errorMessage: 'Offline: Menampilkan data dari cache lokal.',
          );
        } catch (_) {}
      }

      // Jika benar-benar belum ada data sama sekali
      rethrow;
    }
  }

  /// Memuat daftar sholat yang aktif notifikasinya
  Future<Set<String>> getNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_notifSettingsKey);
    if (list != null) {
      return list.toSet();
    }
    // Default aktif untuk semua waktu sholat fardhu
    return {'Subuh', 'Dzuhur', 'Ashar', 'Maghrib', "Isya'"};
  }

  /// Menyimpan pengaturan notifikasi sholat
  Future<void> saveNotificationSettings(Set<String> enabledPrayers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_notifSettingsKey, enabledPrayers.toList());
  }
}
