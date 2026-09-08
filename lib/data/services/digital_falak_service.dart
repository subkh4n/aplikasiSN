import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/prayer_schedule.dart';

/// Service untuk memanggil API Digital Falak (https://www.digitalfalak.com/api/)
class DigitalFalakApiService {
  static const String _baseUrl = 'https://www.digitalfalak.com/api.php';
  final http.Client _client;

  DigitalFalakApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil jadwal sholat berdasarkan tanggal, koordinat dan zona waktu
  Future<PrayerSchedule> getPrayerSchedule({
    required double latitude,
    required double longitude,
    DateTime? date,
    int? timezoneOffsetHours,
    String? cityName,
  }) async {
    final targetDate = date ?? DateTime.now();
    final tz = timezoneOffsetHours ??
        (targetDate.timeZoneOffset.inHours > 0
            ? targetDate.timeZoneOffset.inHours
            : 7); // Default WIB (7)

    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'tgl': targetDate.day.toString(),
      'bln': targetDate.month.toString(),
      'lat': latitude.toStringAsFixed(4),
      'lon': longitude.toStringAsFixed(4),
      'tz': tz.toString(),
      'standar': 'WS',
      'format': '24',
    });

    debugPrint('[DigitalFalakApiService] Fetching: $uri');

    final response = await _client.get(uri).timeout(
      const Duration(seconds: 12),
      onTimeout: () {
        throw Exception('Koneksi ke Digital Falak timeout (12s)');
      },
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      if (json['status'] == 'success' && json['data'] != null) {
        final dataMap = json['data'] as Map<String, dynamic>;
        return PrayerSchedule.fromApiJson(
          data: dataMap,
          cityName: cityName,
          latitude: latitude,
          longitude: longitude,
        );
      } else {
        throw Exception(
            'Respon API tidak berhasil: ${json['message'] ?? 'Data kosong'}');
      }
    } else {
      throw Exception(
          'Gagal mengambil jadwal sholat (HTTP ${response.statusCode})');
    }
  }
}
