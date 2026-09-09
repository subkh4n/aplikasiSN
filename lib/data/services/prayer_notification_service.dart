import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/prayer_schedule.dart';

class PrayerNotificationService {
  static final PrayerNotificationService _instance =
      PrayerNotificationService._internal();
  factory PrayerNotificationService() => _instance;
  PrayerNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  static const String adzanChannelId = 'adzan_prayer_channel_v3';
  static const String adzanChannelName = 'Alarm Adzan Waktu Sholat';
  static const String adzanChannelDesc =
      'Notifikasi pengingat masuk waktu sholat Suara Nabawiy dengan kumandang Adzan';

  static const String shubuhChannelId = 'shubuh_adzan_channel_v1';
  static const String shubuhChannelName = 'Alarm Adzan Sholat Subuh';
  static const String shubuhChannelDesc =
      'Notifikasi kumandang Adzan khusus waktu sholat Subuh Suara Nabawiy';

  static const String tarhimChannelId = 'tarhim_prayer_channel_v3';
  static const String tarhimChannelName = 'Pengingat Tarhim Menjelang Subuh';
  static const String tarhimChannelDesc =
      'Lantunan Shalawat Tarhim menjelang waktu sholat Subuh';

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      // 1. Setup Timezone
      tz.initializeTimeZones();
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      debugPrint('[PrayerNotificationService] Setup timezone error: $e');
      // Fallback ke Asia/Jakarta
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {}
    }

    // 2. Android Initialization Settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Darwin / iOS Settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        debugPrint('[Notification] User tapped: ${details.payload}');
      },
    );

    // 4. Create Notification Channels (Adzan & Tarhim dengan Raw Audio)
    final androidImpl = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    // Hapus channel lama jika ada agar sound resource dan konfigurasi diperbarui
    try {
      await androidImpl?.deleteNotificationChannel('adzan_prayer_channel_v1');
      await androidImpl?.deleteNotificationChannel('adzan_prayer_channel_v2');
      await androidImpl?.deleteNotificationChannel('tarhim_prayer_channel_v1');
      await androidImpl?.deleteNotificationChannel('tarhim_prayer_channel_v2');
    } catch (_) {}

    const AndroidNotificationChannel adzanChannel = AndroidNotificationChannel(
      adzanChannelId,
      adzanChannelName,
      description: adzanChannelDesc,
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('adzan'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
    );

    const AndroidNotificationChannel shubuhChannel = AndroidNotificationChannel(
      shubuhChannelId,
      shubuhChannelName,
      description: shubuhChannelDesc,
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('shubuh'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
    );

    const AndroidNotificationChannel tarhimChannel = AndroidNotificationChannel(
      tarhimChannelId,
      tarhimChannelName,
      description: tarhimChannelDesc,
      importance: Importance.max,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('tarhim'),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      enableVibration: true,
    );

    await androidImpl?.createNotificationChannel(adzanChannel);
    await androidImpl?.createNotificationChannel(shubuhChannel);
    await androidImpl?.createNotificationChannel(tarhimChannel);

    _isInitialized = true;
    debugPrint('[PrayerNotificationService] Initialized successfully with v3 Adzan & Tarhim channels');

    // Otomatis minta izin notifikasi & exact alarm
    await requestNotificationPermission();
  }

  /// Meminta izin notifikasi di Android 13+ dan Exact Alarm
  Future<bool> requestNotificationPermission() async {
    final androidImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidImpl != null) {
      final granted = await androidImpl.requestNotificationsPermission();
      try {
        await androidImpl.requestExactAlarmsPermission();
      } catch (e) {
        debugPrint('[PrayerNotificationService] Error requesting exact alarm: $e');
      }
      return granted ?? false;
    }
    return true;
  }

  /// Menjadwalkan notifikasi sholat hingga 7 hari ke depan (hari ini + 6 hari berikutnya)
  /// agar alarm tetap berbunyi setiap hari tanpa harus membuka tab sholat terus-menerus.
  Future<void> scheduleDailyPrayers({
    required PrayerSchedule schedule,
    required Set<String> enabledPrayers,
    bool enableTarhim = true,
  }) async {
    if (!_isInitialized) await init();

    final now = DateTime.now();

    final prayerTemplates = [
      {'prayerId': 1, 'name': 'Subuh', 'time': schedule.shubuh},
      {'prayerId': 2, 'name': 'Dzuhur', 'time': schedule.dzuhur},
      {'prayerId': 3, 'name': 'Ashar', 'time': schedule.ashar},
      {'prayerId': 4, 'name': 'Maghrib', 'time': schedule.maghrib},
      {'prayerId': 5, 'name': "Isya'", 'time': schedule.isya},
    ];

    // Jadwalkan untuk 7 hari ke depan
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final targetDate = now.add(Duration(days: dayOffset));

      for (final p in prayerTemplates) {
        final prayerId = p['prayerId'] as int;
        final name = p['name'] as String;
        final timeStr = p['time'] as String;
        final notifId = (dayOffset * 10) + prayerId;

        // Batalkan jadwal lama untuk id ini
        await _notificationsPlugin.cancel(notifId);

        if (!enabledPrayers.contains(name)) {
          continue;
        }

        final parts = timeStr.split(':');
        if (parts.length < 2) continue;
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;

        final prayerDateTime = DateTime(
          targetDate.year,
          targetDate.month,
          targetDate.day,
          hour,
          minute,
        );

        // Hanya jadwalkan jika waktu sholat masih di depan (belum terlewat)
        if (prayerDateTime.isAfter(now)) {
          final isSubuh = name == 'Subuh';
          final soundName = isSubuh ? 'shubuh' : 'adzan';
          final channelId = isSubuh ? shubuhChannelId : adzanChannelId;
          final channelName = isSubuh ? shubuhChannelName : adzanChannelName;
          final channelDesc = isSubuh ? shubuhChannelDesc : adzanChannelDesc;

          await _scheduleNotification(
            id: notifId,
            title: 'Waktu Sholat $name Telah Masuk',
            body: 'Saatnya menunaikan ibadah sholat $name untuk wilayah ${schedule.cityName ?? 'Anda'}.',
            scheduledDate: prayerDateTime,
            soundResourceName: soundName,
            channelId: channelId,
            channelName: channelName,
            channelDesc: channelDesc,
          );

          // Jika Subuh aktif dan tarhim diaktifkan, jadwalkan Tarhim 10 menit sebelumnya
          if (name == 'Subuh' && enableTarhim) {
            final tarhimId = (dayOffset * 10) + 100;
            await _notificationsPlugin.cancel(tarhimId);
            final tarhimDateTime =
                prayerDateTime.subtract(const Duration(minutes: 10));
            if (tarhimDateTime.isAfter(now)) {
              await _scheduleNotification(
                id: tarhimId,
                title: 'Menjelang Waktu Subuh (Tarhim)',
                body: '10 menit lagi memasuki waktu sholat Subuh untuk wilayah ${schedule.cityName ?? 'Anda'}.',
                scheduledDate: tarhimDateTime,
                soundResourceName: 'tarhim',
                channelId: tarhimChannelId,
                channelName: tarhimChannelName,
                channelDesc: tarhimChannelDesc,
              );
            }
          }
        }
      }
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String soundResourceName,
    required String channelId,
    required String channelName,
    required String channelDesc,
  }) async {
    try {
      final tzDateTime = tz.TZDateTime(
        tz.local,
        scheduledDate.year,
        scheduledDate.month,
        scheduledDate.day,
        scheduledDate.hour,
        scheduledDate.minute,
      );

      final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(soundResourceName),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        icon: '@mipmap/ic_launcher',
      );

      final NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          sound: '$soundResourceName.mp3',
        ),
      );

      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          tzDateTime,
          platformDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        debugPrint(
            '[PrayerNotificationService] Scheduled [id:$id] $title at $tzDateTime (exactAllowWhileIdle) with sound: $soundResourceName');
      } catch (exactError) {
        debugPrint(
            '[PrayerNotificationService] exactAllowWhileIdle failed ($exactError), falling back to inexactAllowWhileIdle');
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          tzDateTime,
          platformDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        debugPrint(
            '[PrayerNotificationService] Scheduled [id:$id] $title at $tzDateTime (inexactAllowWhileIdle) with sound: $soundResourceName');
      }
    } catch (e) {
      debugPrint('[PrayerNotificationService] Error scheduling notification: $e');
    }
  }

  /// Membunyikan adzan sekarang juga untuk menguji suara, audio channel, dan izin notifikasi
  Future<void> testAdzanAlarmNow({bool isSubuh = false}) async {
    if (!_isInitialized) await init();
    await requestNotificationPermission();

    final soundName = isSubuh ? 'shubuh' : 'adzan';
    final channelId = isSubuh ? shubuhChannelId : adzanChannelId;
    final channelName = isSubuh ? shubuhChannelName : adzanChannelName;
    final channelDesc = isSubuh ? shubuhChannelDesc : adzanChannelDesc;

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound(soundName),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
      icon: '@mipmap/ic_launcher',
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: '$soundName.mp3',
      ),
    );

    await _notificationsPlugin.show(
      999,
      isSubuh ? 'Tes Kumandang Adzan Subuh' : 'Tes Kumandang Adzan Suara Nabawiy',
      isSubuh
          ? 'Alarm Adzan Subuh (raw/shubuh.mp3) berhasil berbunyi dengan sempurna.'
          : 'Alarm adzan berhasil berbunyi! Notifikasi dan suara adzan berfungsi dengan sempurna.',
      platformDetails,
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  Future<void> cancelAll() async {
    await _notificationsPlugin.cancelAll();
  }
}
