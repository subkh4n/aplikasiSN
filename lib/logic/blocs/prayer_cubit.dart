import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/prayer_schedule.dart';
import '../../data/repositories/prayer_repository.dart';
import '../../data/services/location_service.dart';
import '../../data/services/prayer_notification_service.dart';

// ── STATES ──

abstract class PrayerState {
  const PrayerState();
}

class PrayerInitial extends PrayerState {
  const PrayerInitial();
}

class PrayerLoading extends PrayerState {
  const PrayerLoading();
}

class PrayerLoaded extends PrayerState {
  final PrayerSchedule schedule;
  final String locationName;
  final double latitude;
  final double longitude;
  final bool isFromCache;
  final bool isDefaultFallback;
  final NextPrayerInfo nextPrayer;
  final Set<String> enabledNotifications;
  final String? infoMessage;
  final DateTime selectedDate;
  final bool isDateLoading;
  final bool isUpdatingLocation;
  final String? statusNotification;

  const PrayerLoaded({
    required this.schedule,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.isFromCache,
    required this.isDefaultFallback,
    required this.nextPrayer,
    required this.enabledNotifications,
    this.infoMessage,
    required this.selectedDate,
    this.isDateLoading = false,
    this.isUpdatingLocation = false,
    this.statusNotification,
  });

  PrayerLoaded copyWith({
    PrayerSchedule? schedule,
    String? locationName,
    double? latitude,
    double? longitude,
    bool? isFromCache,
    bool? isDefaultFallback,
    NextPrayerInfo? nextPrayer,
    Set<String>? enabledNotifications,
    String? infoMessage,
    DateTime? selectedDate,
    bool? isDateLoading,
    bool? isUpdatingLocation,
    String? statusNotification,
    bool clearStatusNotification = false,
  }) {
    return PrayerLoaded(
      schedule: schedule ?? this.schedule,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isFromCache: isFromCache ?? this.isFromCache,
      isDefaultFallback: isDefaultFallback ?? this.isDefaultFallback,
      nextPrayer: nextPrayer ?? this.nextPrayer,
      enabledNotifications: enabledNotifications ?? this.enabledNotifications,
      infoMessage: infoMessage ?? this.infoMessage,
      selectedDate: selectedDate ?? this.selectedDate,
      isDateLoading: isDateLoading ?? this.isDateLoading,
      isUpdatingLocation: isUpdatingLocation ?? this.isUpdatingLocation,
      statusNotification: clearStatusNotification
          ? null
          : (statusNotification ?? this.statusNotification),
    );
  }
}

class PrayerError extends PrayerState {
  final String message;
  const PrayerError(this.message);
}

// ── CUBIT ──

class PrayerCubit extends Cubit<PrayerState> {
  final PrayerRepository _repository;
  final LocationService _locationService;
  final PrayerNotificationService _notificationService;
  Timer? _countdownTimer;

  PrayerCubit({
    PrayerRepository? repository,
    LocationService? locationService,
    PrayerNotificationService? notificationService,
  })  : _repository = repository ?? PrayerRepository(),
        _locationService = locationService ?? LocationService(),
        _notificationService =
            notificationService ?? PrayerNotificationService(),
        super(const PrayerInitial()) {
    _startCountdownTimer();
  }

  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state is PrayerLoaded) {
        final current = state as PrayerLoaded;
        final updatedNext = current.schedule.getNextPrayer(DateTime.now());
        emit(current.copyWith(nextPrayer: updatedNext));
      }
    });
  }

  void _triggerPrefetchAround(
      DateTime centerDate, double lat, double lon, String city) {
    _repository.prefetchSchedule(
      latitude: lat,
      longitude: lon,
      cityName: city,
      date: centerDate.add(const Duration(days: 1)),
    );
    _repository.prefetchSchedule(
      latitude: lat,
      longitude: lon,
      cityName: city,
      date: centerDate.subtract(const Duration(days: 1)),
    );
  }

  Future<void> loadSchedule({DateTime? date, bool forceRefresh = false}) async {
    final targetDate = date ??
        (state is PrayerLoaded
            ? (state as PrayerLoaded).selectedDate
            : DateTime.now());

    // 1. Ambil lokasi tersimpan / default secara instan (0ms)
    final loc = await _locationService.getSavedLocation();

    // 2. Cek cache offline terlebih dahulu jika tidak dipaksa refresh
    if (!forceRefresh) {
      final cachedSchedule = await _repository.getCachedSchedule(
        latitude: loc.latitude,
        longitude: loc.longitude,
        cityName: loc.cityName,
        date: targetDate,
      );

      if (cachedSchedule != null) {
        final notifSettings = await _repository.getNotificationSettings();
        final nextPrayer = cachedSchedule.getNextPrayer(DateTime.now());

        emit(PrayerLoaded(
          schedule: cachedSchedule,
          locationName: loc.cityName,
          latitude: loc.latitude,
          longitude: loc.longitude,
          isFromCache: true,
          isDefaultFallback: loc.isDefaultFallback,
          nextPrayer: nextPrayer,
          enabledNotifications: notifSettings,
          selectedDate: targetDate,
        ));

        // Sinkronisasi GPS di latar belakang secara non-blocking
        _syncGpsInBackground(targetDate);
        return;
      }
    }

    emit(const PrayerLoading());

    try {
      // 3. Ambil jadwal sholat menggunakan lokasi tersimpan/default (cepat ~300ms)
      final repoResult = await _repository.getPrayerSchedule(
        latitude: loc.latitude,
        longitude: loc.longitude,
        cityName: loc.cityName,
        date: targetDate,
        forceRefresh: forceRefresh,
      );

      final notifSettings = await _repository.getNotificationSettings();
      await _notificationService.scheduleDailyPrayers(
        schedule: repoResult.schedule,
        enabledPrayers: notifSettings,
      );

      final nextPrayer = repoResult.schedule.getNextPrayer(DateTime.now());

      emit(PrayerLoaded(
        schedule: repoResult.schedule,
        locationName: loc.cityName,
        latitude: loc.latitude,
        longitude: loc.longitude,
        isFromCache: repoResult.isFromCache,
        isDefaultFallback: loc.isDefaultFallback,
        nextPrayer: nextPrayer,
        enabledNotifications: notifSettings,
        infoMessage: repoResult.errorMessage,
        selectedDate: targetDate,
      ));

      _triggerPrefetchAround(
          targetDate, loc.latitude, loc.longitude, loc.cityName);

      // Sinkronisasi GPS di latar belakang secara non-blocking
      _syncGpsInBackground(targetDate);
    } catch (e) {
      emit(PrayerError(
          'Tidak dapat memuat jadwal sholat. Pastikan terhubung internet setidaknya satu kali untuk menyimpan cache lokal.\n($e)'));
    }
  }

  /// Sinkronisasi GPS di latar belakang (tanpa memblokir tampilan UI)
  Future<void> _syncGpsInBackground(DateTime targetDate) async {
    try {
      final gpsLoc = await _locationService.determinePosition(requestPermissionIfNeeded: false);
      if (gpsLoc.isDefaultFallback) return;

      if (state is PrayerLoaded) {
        final current = state as PrayerLoaded;
        final latDiff = (current.latitude - gpsLoc.latitude).abs();
        final lonDiff = (current.longitude - gpsLoc.longitude).abs();

        if (latDiff > 0.05 || lonDiff > 0.05 || current.locationName != gpsLoc.cityName) {
          final repoResult = await _repository.getPrayerSchedule(
            latitude: gpsLoc.latitude,
            longitude: gpsLoc.longitude,
            cityName: gpsLoc.cityName,
            date: targetDate,
          );

          final notifSettings = await _repository.getNotificationSettings();
          await _notificationService.scheduleDailyPrayers(
            schedule: repoResult.schedule,
            enabledPrayers: notifSettings,
          );

          final nextPrayer = repoResult.schedule.getNextPrayer(DateTime.now());

          emit(current.copyWith(
            schedule: repoResult.schedule,
            locationName: gpsLoc.cityName,
            latitude: gpsLoc.latitude,
            longitude: gpsLoc.longitude,
            isDefaultFallback: false,
            isFromCache: repoResult.isFromCache,
            nextPrayer: nextPrayer,
          ));

          _triggerPrefetchAround(
              targetDate, gpsLoc.latitude, gpsLoc.longitude, gpsLoc.cityName);
        }
      }
    } catch (_) {}
  }

  /// Mengganti tanggal dengan transisi mulus tanpa me-reload seluruh halaman
  Future<void> changeDate(DateTime newDate) async {
    if (state is! PrayerLoaded) {
      await loadSchedule(date: newDate);
      return;
    }

    final current = state as PrayerLoaded;
    if (current.selectedDate.year == newDate.year &&
        current.selectedDate.month == newDate.month &&
        current.selectedDate.day == newDate.day) {
      return;
    }

    // 1. Cek cache (cepat / instan 0ms)
    final cachedSchedule = await _repository.getCachedSchedule(
      latitude: current.latitude,
      longitude: current.longitude,
      cityName: current.locationName,
      date: newDate,
    );

    if (cachedSchedule != null) {
      final nextPrayer = cachedSchedule.getNextPrayer(DateTime.now());
      emit(current.copyWith(
        schedule: cachedSchedule,
        selectedDate: newDate,
        nextPrayer: nextPrayer,
        isDateLoading: false,
        clearStatusNotification: true,
      ));

      _triggerPrefetchAround(
          newDate, current.latitude, current.longitude, current.locationName);
      return;
    }

    // 2. Jika belum ada di cache: perbarui tanggal & tampilkan indikator halus tanpa reload halaman
    emit(current.copyWith(
      selectedDate: newDate,
      isDateLoading: true,
      clearStatusNotification: true,
    ));

    try {
      final repoResult = await _repository.getPrayerSchedule(
        latitude: current.latitude,
        longitude: current.longitude,
        cityName: current.locationName,
        date: newDate,
      );

      final nextPrayer = repoResult.schedule.getNextPrayer(DateTime.now());
      emit(current.copyWith(
        schedule: repoResult.schedule,
        selectedDate: newDate,
        isFromCache: repoResult.isFromCache,
        nextPrayer: nextPrayer,
        isDateLoading: false,
      ));

      _triggerPrefetchAround(
          newDate, current.latitude, current.longitude, current.locationName);
    } catch (e) {
      emit(current.copyWith(
        isDateLoading: false,
        statusNotification: 'Gagal memuat jadwal untuk tanggal tersebut ($e)',
      ));
    }
  }

  /// Memperbarui lokasi GPS tanpa me-reload halaman
  Future<void> updateLocation() async {
    if (state is! PrayerLoaded) {
      await loadSchedule(forceRefresh: true);
      return;
    }

    final current = state as PrayerLoaded;
    if (current.isUpdatingLocation) return;

    emit(current.copyWith(
      isUpdatingLocation: true,
      statusNotification: 'Sedang menyelaraskan lokasi GPS...',
    ));

    try {
      final loc = await _locationService.determinePosition();

      final repoResult = await _repository.getPrayerSchedule(
        latitude: loc.latitude,
        longitude: loc.longitude,
        cityName: loc.cityName,
        date: current.selectedDate,
        forceRefresh: true,
      );

      final notifSettings = await _repository.getNotificationSettings();
      await _notificationService.scheduleDailyPrayers(
        schedule: repoResult.schedule,
        enabledPrayers: notifSettings,
      );

      final nextPrayer = repoResult.schedule.getNextPrayer(DateTime.now());

      emit(PrayerLoaded(
        schedule: repoResult.schedule,
        locationName: loc.cityName,
        latitude: loc.latitude,
        longitude: loc.longitude,
        isFromCache: repoResult.isFromCache,
        isDefaultFallback: loc.isDefaultFallback,
        nextPrayer: nextPrayer,
        enabledNotifications: notifSettings,
        selectedDate: current.selectedDate,
        isUpdatingLocation: false,
        isDateLoading: false,
        statusNotification: 'Lokasi berhasil diperbarui: ${loc.cityName}',
      ));

      _triggerPrefetchAround(
          current.selectedDate, loc.latitude, loc.longitude, loc.cityName);
    } catch (e) {
      emit(current.copyWith(
        isUpdatingLocation: false,
        statusNotification:
            'Gagal memperbarui lokasi. Menggunakan lokasi sebelumnya.',
      ));
    }
  }

  void nextDay() {
    if (state is PrayerLoaded) {
      final current = state as PrayerLoaded;
      changeDate(current.selectedDate.add(const Duration(days: 1)));
    }
  }

  void previousDay() {
    if (state is PrayerLoaded) {
      final current = state as PrayerLoaded;
      changeDate(current.selectedDate.subtract(const Duration(days: 1)));
    }
  }

  void setDate(DateTime date) {
    changeDate(date);
  }

  void clearStatusNotification() {
    if (state is PrayerLoaded) {
      emit((state as PrayerLoaded).copyWith(clearStatusNotification: true));
    }
  }

  Future<void> toggleNotification(String prayerName) async {
    if (state is! PrayerLoaded) return;
    final current = state as PrayerLoaded;

    final updated = Set<String>.from(current.enabledNotifications);
    if (updated.contains(prayerName)) {
      updated.remove(prayerName);
    } else {
      updated.add(prayerName);
      // Minta izin notifikasi jika belum
      await _notificationService.requestNotificationPermission();
    }

    await _repository.saveNotificationSettings(updated);

    // Jadwalkan ulang
    await _notificationService.scheduleDailyPrayers(
      schedule: current.schedule,
      enabledPrayers: updated,
    );

    emit(current.copyWith(enabledNotifications: updated));
  }

  @override
  Future<void> close() {
    _countdownTimer?.cancel();
    return super.close();
  }
}
