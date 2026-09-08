import 'package:hijri/hijri_calendar.dart';

/// Helper untuk formatting tanggal Masehi dan Hijriah (Tradisi Falakiyah NU)
class DateHelper {
  static const List<String> gregorianMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember'
  ];

  static const List<String> dayNames = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];

  static const List<String> hijriMonths = [
    'Muharram',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    'Sya\'ban',
    'Ramadhan',
    'Syawal',
    'Dzulqa\'dah',
    'Dzulhijjah'
  ];

  /// Format Masehi: "7 September 2026"
  static String formatGregorian(DateTime date) {
    final month = gregorianMonths[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  /// Format Masehi dengan Hari: "Senin, 7 September 2026"
  static String formatFullGregorian(DateTime date) {
    final dayName = dayNames[date.weekday - 1];
    final month = gregorianMonths[date.month - 1];
    return '$dayName, ${date.day} $month ${date.year}';
  }

  /// Format Hari Lengkap dengan Pasaran: "Selasa Pon, 8 September 2026"
  static String formatFullWithPasaran(DateTime date) {
    final dayName = dayNames[date.weekday - 1];
    final pasaran = getPasaran(date);
    final month = gregorianMonths[date.month - 1];
    return '$dayName $pasaran, ${date.day} $month ${date.year}';
  }

  /// Pasaran Jawa (Pancawara): Legi, Pahing, Pon, Wage, Kliwon
  static const List<String> pasaranList = [
    'Wage',
    'Kliwon',
    'Legi',
    'Pahing',
    'Pon'
  ];

  /// Menghitung Pasaran Jawa 100% akurat secara matematis
  static String getPasaran(DateTime date) {
    // 1 Januari 1970 adalah Kamis Wage
    final base = DateTime(1970, 1, 1);
    final diff = date.difference(base).inDays;
    final index = (diff % 5 + 5) % 5;
    return pasaranList[index];
  }

  /// Konversi angka biasa ke Angka Arab (contoh: 26 -> ۲٦)
  static String toArabicDigits(int number) {
    const arabicDigits = ['٠', '١', '۲', '۳', '٤', '٥', '٦', '۷', '۸', '۹'];
    return number.toString().split('').map((c) {
      final digit = int.tryParse(c);
      return digit != null ? arabicDigits[digit] : c;
    }).join();
  }

  /// Mengambil objek HijriCalendar untuk suatu tanggal
  static HijriCalendar getHijri(DateTime date) {
    return HijriCalendar.fromDate(date);
  }

  /// Format Hijriah: "25 Rabiul Awal 1448"
  static String formatHijri(DateTime date) {
    try {
      final h = HijriCalendar.fromDate(date);
      final mIndex = (h.hMonth - 1).clamp(0, 11);
      final month = hijriMonths[mIndex];
      return '${h.hDay} $month ${h.hYear}';
    } catch (_) {
      return '';
    }
  }

  /// Mendapatkan rentang bulan Hijriah dalam 1 bulan Masehi (contoh: "Rabiul Awal - Rabiul Akhir 1448")
  static String getHijriMonthSpan(int year, int month) {
    try {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 0);

      final hStart = HijriCalendar.fromDate(start);
      final hEnd = HijriCalendar.fromDate(end);

      final startMonthName = hijriMonths[(hStart.hMonth - 1).clamp(0, 11)];
      final endMonthName = hijriMonths[(hEnd.hMonth - 1).clamp(0, 11)];

      if (hStart.hMonth == hEnd.hMonth) {
        return '$startMonthName ${hEnd.hYear}';
      }
      return '$startMonthName - $endMonthName ${hEnd.hYear}';
    } catch (_) {
      return '';
    }
  }

  /// Memeriksa apakah tanggal tersebut adalah hari anjuran puasa (Senin, Kamis, Ayyamul Bidh, dll.)
  static FastingInfo? getFastingInfo(DateTime date) {
    final h = HijriCalendar.fromDate(date);

    // Hari yang diharamkan puasa: 1 Syawal (Idul Fitri), 10 Dzulhijjah (Idul Adha), 11-13 Dzulhijjah (Hari Tasyrik)
    if (h.hMonth == 10 && h.hDay == 1) return null;
    if (h.hMonth == 12 && (h.hDay >= 10 && h.hDay <= 13)) return null;

    // 1. Bulan Ramadhan (Puasa Wajib)
    if (h.hMonth == 9) {
      return FastingInfo(
        title: 'Puasa Ramadhan Hari ke-${h.hDay}',
        type: FastingType.wajib,
        description: 'Puasa Wajib di Bulan Suci Ramadhan',
      );
    }

    // 2. Puasa Arafah (9 Dzulhijjah)
    if (h.hMonth == 12 && h.hDay == 9) {
      return const FastingInfo(
        title: 'Puasa Sunnah Arafah',
        type: FastingType.sunnahUtama,
        description: 'Menghapus dosa setahun yang lalu dan setahun yang akan datang',
      );
    }

    // 3. Puasa Tarwiyah (8 Dzulhijjah)
    if (h.hMonth == 12 && h.hDay == 8) {
      return const FastingInfo(
        title: 'Puasa Sunnah Tarwiyah',
        type: FastingType.sunnahUtama,
        description: 'Puasa sunnah pada 8 Dzulhijjah sebelum hari Arafah',
      );
    }

    // 4. Puasa Asyura (10 Muharram) & Tasu'a (9 Muharram)
    if (h.hMonth == 1 && h.hDay == 10) {
      return const FastingInfo(
        title: 'Puasa Sunnah Asyura',
        type: FastingType.sunnahUtama,
        description: 'Puasa sunnah pada 10 Muharram yang menghapus dosa setahun',
      );
    }
    if (h.hMonth == 1 && h.hDay == 9) {
      return const FastingInfo(
        title: 'Puasa Sunnah Tasu\'a',
        type: FastingType.sunnahUtama,
        description: 'Puasa sunnah pada 9 Muharram penyerta hari Asyura',
      );
    }

    // 5. Puasa Ayyamul Bidh (13, 14, 15 Hijriah)
    if (h.hDay == 13 || h.hDay == 14 || h.hDay == 15) {
      final monthName = hijriMonths[(h.hMonth - 1).clamp(0, 11)];
      return FastingInfo(
        title: 'Puasa Sunnah Ayyamul Bidh ($monthName)',
        type: FastingType.ayyamulBidh,
        description: 'Puasa hari-hari putih tanggal 13, 14, 15 $monthName',
      );
    }

    // 6. Puasa Sunnah Senin & Kamis
    if (date.weekday == DateTime.monday) {
      return const FastingInfo(
        title: 'Puasa Sunnah Senin',
        type: FastingType.seninKamis,
        description: 'Amalan puasa sunnah hari Senin, hari diangkatnya amalan',
      );
    }
    if (date.weekday == DateTime.thursday) {
      return const FastingInfo(
        title: 'Puasa Sunnah Kamis',
        type: FastingType.seninKamis,
        description: 'Amalan puasa sunnah hari Kamis, hari diangkatnya amalan',
      );
    }

    return null;
  }

  /// Mengambil seluruh jadwal puasa dalam bulan Masehi tertentu
  static List<FastingDayItem> getFastingDaysInMonth(int year, int month) {
    final List<FastingDayItem> list = [];
    final daysInMonth = DateTime(year, month + 1, 0).day;

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      final fasting = getFastingInfo(date);
      if (fasting != null) {
        list.add(FastingDayItem(
          date: date,
          title: fasting.title,
          hijriDate: formatHijri(date),
          gregorianFormatted: formatFullGregorian(date),
          description: fasting.description,
          type: fasting.type,
        ));
      }
    }
    return list;
  }

  /// Format hitung mundur: "- 03 : 04 : 16"
  static String formatCountdown(Duration duration) {
    final totalSeconds = duration.inSeconds;
    if (totalSeconds <= 0) {
      return '00 : 00 : 00';
    }
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '- $hours : $minutes : $seconds';
  }
}

enum FastingType {
  seninKamis,
  ayyamulBidh,
  sunnahUtama,
  wajib,
}

class FastingInfo {
  final String title;
  final FastingType type;
  final String description;

  const FastingInfo({
    required this.title,
    required this.type,
    required this.description,
  });
}

class FastingDayItem {
  final DateTime date;
  final String title;
  final String hijriDate;
  final String gregorianFormatted;
  final String description;
  final FastingType type;

  const FastingDayItem({
    required this.date,
    required this.title,
    required this.hijriDate,
    required this.gregorianFormatted,
    required this.description,
    required this.type,
  });
}
