/// Model untuk representasi data jadwal sholat harian dari API Digital Falak
class PrayerSchedule {
  final String tanggal;
  final String imsak;
  final String shubuh;
  final String terbit;
  final String dhuha;
  final String dzuhur;
  final String ashar;
  final String maghrib;
  final String isya;
  final String bayanganQiblat;
  final String? selisih;
  final String? cityName;
  final double? latitude;
  final double? longitude;
  final DateTime? cachedAt;

  const PrayerSchedule({
    required this.tanggal,
    required this.imsak,
    required this.shubuh,
    required this.terbit,
    required this.dhuha,
    required this.dzuhur,
    required this.ashar,
    required this.maghrib,
    required this.isya,
    required this.bayanganQiblat,
    this.selisih,
    this.cityName,
    this.latitude,
    this.longitude,
    this.cachedAt,
  });

  factory PrayerSchedule.fromApiJson({
    required Map<String, dynamic> data,
    String? cityName,
    double? latitude,
    double? longitude,
  }) {
    return PrayerSchedule(
      tanggal: data['tanggal']?.toString() ?? '',
      imsak: data['imsak']?.toString() ?? '',
      shubuh: data['shubuh']?.toString() ?? '',
      terbit: data['terbit']?.toString() ?? '',
      dhuha: data['dhuha']?.toString() ?? '',
      dzuhur: data['dzuhur']?.toString() ?? '',
      ashar: data['ashar']?.toString() ?? '',
      maghrib: data['maghrib']?.toString() ?? '',
      isya: data['isya']?.toString() ?? '',
      bayanganQiblat: data['bayangan_qiblat']?.toString() ?? '',
      selisih: data['selisih']?.toString(),
      cityName: cityName,
      latitude: latitude,
      longitude: longitude,
      cachedAt: DateTime.now(),
    );
  }

  factory PrayerSchedule.fromJson(Map<String, dynamic> json) {
    return PrayerSchedule(
      tanggal: json['tanggal']?.toString() ?? '',
      imsak: json['imsak']?.toString() ?? '',
      shubuh: json['shubuh']?.toString() ?? '',
      terbit: json['terbit']?.toString() ?? '',
      dhuha: json['dhuha']?.toString() ?? '',
      dzuhur: json['dzuhur']?.toString() ?? '',
      ashar: json['ashar']?.toString() ?? '',
      maghrib: json['maghrib']?.toString() ?? '',
      isya: json['isya']?.toString() ?? '',
      bayanganQiblat: json['bayangan_qiblat']?.toString() ?? '',
      selisih: json['selisih']?.toString(),
      cityName: json['cityName']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      cachedAt: json['cachedAt'] != null
          ? DateTime.tryParse(json['cachedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tanggal': tanggal,
      'imsak': imsak,
      'shubuh': shubuh,
      'terbit': terbit,
      'dhuha': dhuha,
      'dzuhur': dzuhur,
      'ashar': ashar,
      'maghrib': maghrib,
      'isya': isya,
      'bayangan_qiblat': bayanganQiblat,
      'selisih': selisih,
      'cityName': cityName,
      'latitude': latitude,
      'longitude': longitude,
      'cachedAt': cachedAt?.toIso8601String(),
    };
  }

  PrayerSchedule copyWith({
    String? cityName,
    double? latitude,
    double? longitude,
    DateTime? cachedAt,
  }) {
    return PrayerSchedule(
      tanggal: tanggal,
      imsak: imsak,
      shubuh: shubuh,
      terbit: terbit,
      dhuha: dhuha,
      dzuhur: dzuhur,
      ashar: ashar,
      maghrib: maghrib,
      isya: isya,
      bayanganQiblat: bayanganQiblat,
      selisih: selisih,
      cityName: cityName ?? this.cityName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      cachedAt: cachedAt ?? this.cachedAt,
    );
  }

  /// Daftar jadwal sholat utama untuk ditampilkan di UI
  List<PrayerItem> get prayerItems => [
        PrayerItem(name: 'Imsak', time: imsak, isFardhu: false),
        PrayerItem(name: 'Subuh', time: shubuh, isFardhu: true),
        PrayerItem(name: 'Terbit', time: terbit, isFardhu: false),
        PrayerItem(name: 'Dhuha', time: dhuha, isFardhu: false),
        PrayerItem(name: 'Dzuhur', time: dzuhur, isFardhu: true),
        PrayerItem(name: 'Ashar', time: ashar, isFardhu: true),
        PrayerItem(name: 'Maghrib', time: maghrib, isFardhu: true),
        PrayerItem(name: "Isya'", time: isya, isFardhu: true),
      ];

  /// Menghitung sholat berikutnya dari waktu [now]
  NextPrayerInfo getNextPrayer(DateTime now) {
    DateTime parseTime(String timeStr) {
      final parts = timeStr.split(':');
      if (parts.length < 2) return now;
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      return DateTime(now.year, now.month, now.day, h, m);
    }

    final subuhTime = parseTime(shubuh);
    final dzuhurTime = parseTime(dzuhur);
    final asharTime = parseTime(ashar);
    final maghribTime = parseTime(maghrib);
    final isyaTime = parseTime(isya);

    if (now.isBefore(subuhTime)) {
      return NextPrayerInfo(
        name: 'Subuh',
        time: shubuh,
        targetTime: subuhTime,
        remaining: subuhTime.difference(now),
      );
    } else if (now.isBefore(dzuhurTime)) {
      return NextPrayerInfo(
        name: 'Dzuhur',
        time: dzuhur,
        targetTime: dzuhurTime,
        remaining: dzuhurTime.difference(now),
      );
    } else if (now.isBefore(asharTime)) {
      return NextPrayerInfo(
        name: 'Ashar',
        time: ashar,
        targetTime: asharTime,
        remaining: asharTime.difference(now),
      );
    } else if (now.isBefore(maghribTime)) {
      return NextPrayerInfo(
        name: 'Maghrib',
        time: maghrib,
        targetTime: maghribTime,
        remaining: maghribTime.difference(now),
      );
    } else if (now.isBefore(isyaTime)) {
      return NextPrayerInfo(
        name: "Isya'",
        time: isya,
        targetTime: isyaTime,
        remaining: isyaTime.difference(now),
      );
    } else {
      // Setelah Isya -> Menuju Subuh besok
      final tomorrowSubuh = subuhTime.add(const Duration(days: 1));
      return NextPrayerInfo(
        name: 'Subuh',
        time: shubuh,
        targetTime: tomorrowSubuh,
        remaining: tomorrowSubuh.difference(now),
      );
    }
  }
}

class PrayerItem {
  final String name;
  final String time;
  final bool isFardhu;

  const PrayerItem({
    required this.name,
    required this.time,
    required this.isFardhu,
  });
}

class NextPrayerInfo {
  final String name;
  final String time;
  final DateTime targetTime;
  final Duration remaining;

  const NextPrayerInfo({
    required this.name,
    required this.time,
    required this.targetTime,
    required this.remaining,
  });

  String get formattedRemaining {
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final seconds = remaining.inSeconds % 60;
    if (hours > 0) {
      return '- ${hours}j ${minutes}m ${seconds}d';
    }
    return '- ${minutes}m ${seconds}d';
  }

  String get formattedCountdown {
    final totalSeconds = remaining.inSeconds;
    if (totalSeconds <= 0) {
      return '00 : 00 : 00';
    }
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '- $hours : $minutes : $seconds';
  }
}
