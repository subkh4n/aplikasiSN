import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/holiday_item.dart';

/// Layanan untuk mengambil data Hari Libur Nasional & Cuti Bersama
/// Referensi API: https://api.kemendesa.link/libur-nasional/api/holidays/{year}.json
class HolidayService {
  static final HolidayService _instance = HolidayService._internal();
  factory HolidayService() => _instance;
  HolidayService._internal();

  final http.Client _client = http.Client();
  final Map<int, List<HolidayItem>> _cacheByYear = {};

  static const String _baseUrl =
      'https://api.kemendesa.link/libur-nasional/api/holidays';

  /// Mengambil data hari libur untuk tahun tertentu (dengan cache lokal & fallback)
  Future<List<HolidayItem>> getHolidays({int? year, bool forceRefresh = false}) async {
    final targetYear = year ?? DateTime.now().year;

    // 1. Cek memory cache
    if (!forceRefresh && _cacheByYear.containsKey(targetYear)) {
      return _cacheByYear[targetYear]!;
    }

    // 2. Cek SharedPreferences cache
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'holidays_cache_$targetYear';
    if (!forceRefresh) {
      final cachedJson = prefs.getString(cacheKey);
      if (cachedJson != null) {
        try {
          final List<dynamic> list = jsonDecode(cachedJson);
          final items = list
              .map((e) => HolidayItem.fromJson(e as Map<String, dynamic>))
              .toList();
          _cacheByYear[targetYear] = items;
          debugPrint('[HolidayService] Loaded ${items.length} holidays from cache ($targetYear)');
          return items;
        } catch (e) {
          debugPrint('[HolidayService] Failed to parse cached holidays: $e');
        }
      }
    }

    // 3. Ambil dari API
    try {
      final uri = Uri.parse('$_baseUrl/$targetYear.json');
      final response = await _client.get(uri).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> decoded = jsonDecode(response.body);
        if (decoded['data'] is List) {
          final List<dynamic> list = decoded['data'] as List<dynamic>;
          final items = list
              .map((e) => HolidayItem.fromJson(e as Map<String, dynamic>))
              .toList();

          _cacheByYear[targetYear] = items;
          await prefs.setString(
            cacheKey,
            jsonEncode(items.map((e) => e.toJson()).toList()),
          );
          debugPrint('[HolidayService] Fetched ${items.length} holidays from API ($targetYear)');
          return items;
        }
      }
    } catch (e) {
      debugPrint('[HolidayService] Network fetch failed: $e. Using fallback.');
    }

    // 4. Offline Fallback (SKB 3 Menteri 2026)
    if (targetYear == 2026) {
      final fallback = _get2026FallbackHolidays();
      _cacheByYear[targetYear] = fallback;
      return fallback;
    }

    return _cacheByYear[targetYear] ?? [];
  }

  /// Data Hari Istimewa / Peringatan Penting (misalnya tokoh NU & Hari Besar Islam non-libur nasional)
  final Map<int, List<HolidayItem>> _specialDaysByYear = {
    2026: [
      const HolidayItem(
        date: '2026-01-31',
        name: 'Harlah Nahdlatul Ulama (NU)',
        isSpecial: true,
      ),
      const HolidayItem(
        date: '2026-08-04',
        name: 'Wafatnya KH As\'ad Syamsul Arifin, tokoh penting Nahdlatul Ulama',
        isSpecial: true,
      ),
      const HolidayItem(
        date: '2026-08-23',
        name: 'Hari lahir KH Bisri Syamsuri',
        isSpecial: true,
      ),
      const HolidayItem(
        date: '2026-10-22',
        name: 'Hari Santri Nasional',
        isSpecial: true,
      ),
    ],
  };

  /// Set tanggal yang ditandai sendiri oleh pengguna (format 'YYYY-MM-DD')
  final Set<String> _userMarkedSpecialDates = {};

  /// Inisialisasi data hari istimewa yang ditandai pengguna dari SharedPreferences
  Future<void> loadUserMarkedDates() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('user_marked_special_dates') ?? [];
      _userMarkedSpecialDates.clear();
      _userMarkedSpecialDates.addAll(list);
    } catch (e) {
      debugPrint('[HolidayService] Error loading user marked dates: $e');
    }
  }

  /// Toggle penandaan hari istimewa oleh pengguna
  Future<bool> toggleUserSpecialDate(DateTime date, {String? customName}) async {
    final dateStr = _formatDateKey(date);
    final prefs = await SharedPreferences.getInstance();

    final bool isNowMarked;
    if (_userMarkedSpecialDates.contains(dateStr)) {
      _userMarkedSpecialDates.remove(dateStr);
      isNowMarked = false;
    } else {
      _userMarkedSpecialDates.add(dateStr);
      isNowMarked = true;
    }

    await prefs.setStringList(
      'user_marked_special_dates',
      _userMarkedSpecialDates.toList(),
    );
    return isNowMarked;
  }

  /// Mengecek apakah suatu tanggal adalah hari istimewa (ditandai sendiri atau peringatan)
  bool isSpecialDay(DateTime date) {
    final dateStr = _formatDateKey(date);
    if (_userMarkedSpecialDates.contains(dateStr)) {
      return true;
    }
    final specials = _specialDaysByYear[date.year] ?? [];
    return specials.any((item) => item.date == dateStr);
  }

  /// Mengambil data hari istimewa untuk suatu tanggal jika ada
  HolidayItem? getSpecialDayForDate(DateTime date) {
    final dateStr = _formatDateKey(date);
    final specials = _specialDaysByYear[date.year] ?? [];
    for (final s in specials) {
      if (s.date == dateStr) return s;
    }
    if (_userMarkedSpecialDates.contains(dateStr)) {
      return HolidayItem(
        date: dateStr,
        name: 'Hari Istimewa yang Ditandai',
        isSpecial: true,
      );
    }
    return null;
  }

  /// Mengambil semua peristiwa (Hari Libur Nasional + Hari Istimewa) untuk bulan tertentu
  List<HolidayItem> getAllEventsForMonth(int year, int month) {
    final holidays = getHolidaysForMonthSync(year, month);
    final specials = (_specialDaysByYear[year] ?? [])
        .where((s) => s.date.startsWith('$year-${month.toString().padLeft(2, '0')}-'))
        .toList();

    // Tambahkan hari istimewa yang ditandai pengguna
    final monthPrefix = '$year-${month.toString().padLeft(2, '0')}-';
    for (final dateStr in _userMarkedSpecialDates) {
      if (dateStr.startsWith(monthPrefix)) {
        final alreadyExists = specials.any((s) => s.date == dateStr);
        if (!alreadyExists) {
          specials.add(HolidayItem(
            date: dateStr,
            name: 'Hari Istimewa yang Ditandai',
            isSpecial: true,
          ));
        }
      }
    }

    final combined = <HolidayItem>[...holidays, ...specials];
    combined.sort((a, b) => a.date.compareTo(b.date));
    return combined;
  }

  /// Mengambil hari libur dalam bulan tertentu
  List<HolidayItem> getHolidaysForMonthSync(int year, int month) {
    final holidays = _cacheByYear[year] ?? (year == 2026 ? _get2026FallbackHolidays() : []);
    final monthStr = month.toString().padLeft(2, '0');
    final prefix = '$year-$monthStr-';

    return holidays.where((h) => h.date.startsWith(prefix)).toList();
  }

  /// Mengecek apakah suatu tanggal adalah hari libur nasional
  HolidayItem? getHolidayForDate(DateTime date) {
    final yearHolidays = _cacheByYear[date.year] ??
        (date.year == 2026 ? _get2026FallbackHolidays() : []);

    final dateStr = _formatDateKey(date);

    for (final h in yearHolidays) {
      if (h.date == dateStr) {
        return h;
      }
    }
    return null;
  }

  String _formatDateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Data Hari Libur Nasional & Cuti Bersama 2026 (SKB 3 Menteri) sebagai fallback offline
  List<HolidayItem> _get2026FallbackHolidays() {
    return const [
      HolidayItem(date: '2026-01-01', name: 'Tahun Baru 2026 Masehi', isCivic: true),
      HolidayItem(date: '2026-01-16', name: 'Isra Mikraj Nabi Muhammad S.A.W.', isReligious: true),
      HolidayItem(date: '2026-02-16', name: 'Tahun Baru Imlek 2577 Kongzili', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-02-17', name: 'Tahun Baru Imlek 2577 Kongzili', isReligious: true),
      HolidayItem(date: '2026-03-18', name: 'Hari Suci Nyepi (Tahun Baru Saka 1948)', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-03-19', name: 'Hari Suci Nyepi (Tahun Baru Saka 1948)', isReligious: true),
      HolidayItem(date: '2026-03-20', name: 'Idul Fitri 1447 Hijriah', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-03-21', name: 'Idul Fitri 1447 Hijriah', isReligious: true),
      HolidayItem(date: '2026-03-22', name: 'Idul Fitri 1447 Hijriah', isReligious: true),
      HolidayItem(date: '2026-03-23', name: 'Idul Fitri 1447 Hijriah', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-03-24', name: 'Idul Fitri 1447 Hijriah', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-04-03', name: 'Wafat Yesus Kristus', isReligious: true),
      HolidayItem(date: '2026-04-05', name: 'Kebangkitan Yesus Kristus (Paskah)', isReligious: true),
      HolidayItem(date: '2026-05-01', name: 'Hari Buruh Internasional', isCivic: true),
      HolidayItem(date: '2026-05-14', name: 'Kenaikan Yesus Kristus', isReligious: true),
      HolidayItem(date: '2026-05-15', name: 'Kenaikan Yesus Kristus', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-05-27', name: 'Idul Adha 1447 Hijriah', isReligious: true),
      HolidayItem(date: '2026-05-28', name: 'Idul Adha 1447 Hijriah', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-05-31', name: 'Hari Raya Waisak 2570 BE', isReligious: true),
      HolidayItem(date: '2026-06-01', name: 'Hari Lahir Pancasila', isCivic: true),
      HolidayItem(date: '2026-06-16', name: '1 Muharam Tahun Baru Islam 1448 Hijriah', isReligious: true),
      HolidayItem(date: '2026-08-17', name: 'Proklamasi Kemerdekaan', isCivic: true),
      HolidayItem(date: '2026-08-25', name: 'Maulid Nabi Muhammad S.A.W.', isReligious: true),
      HolidayItem(date: '2026-12-24', name: 'Kelahiran Yesus Kristus', isReligious: true, isCutiBersama: true),
      HolidayItem(date: '2026-12-25', name: 'Kelahiran Yesus Kristus', isReligious: true),
    ];
  }
}
