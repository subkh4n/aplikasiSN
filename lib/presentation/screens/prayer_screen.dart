import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants.dart';
import '../../core/date_helper.dart';
import '../../data/models/prayer_schedule.dart';
import '../../data/services/prayer_notification_service.dart';
import '../../logic/blocs/prayer_cubit.dart';
import '../widgets/mosque_header_background.dart';

/// Halaman Jadwal Sholat sesuai tata letak Slide 2, diselaraskan dengan tema MAIN (Dark & Gold Amber)
class PrayerScreen extends StatelessWidget {
  final VoidCallback? onBackPressed;

  const PrayerScreen({super.key, this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return _PrayerScreenView(onBackPressed: onBackPressed);
  }
}

class _PrayerScreenView extends StatelessWidget {
  final VoidCallback? onBackPressed;

  const _PrayerScreenView({this.onBackPressed});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocConsumer<PrayerCubit, PrayerState>(
        listener: (context, state) {
          if (state is PrayerLoaded) {
            final msg = state.statusNotification ?? state.infoMessage;
            if (msg != null && msg.isNotEmpty) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      if (state.isUpdatingLocation)
                        const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.gold,
                            ),
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(
                            Icons.info_outline,
                            color: AppColors.gold,
                            size: 18,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          msg,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: AppColors.surface,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: AppColors.gold.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  duration: Duration(seconds: state.isUpdatingLocation ? 4 : 2),
                ),
              );
              context.read<PrayerCubit>().clearStatusNotification();
            }
          }
        },
        builder: (context, state) {
          if (state is PrayerLoading || state is PrayerInitial) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.gold),
                  SizedBox(height: 16),
                  Text(
                    'Menyelaraskan waktu sholat...',
                    style: TextStyle(color: AppColors.white70, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          if (state is PrayerError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: AppColors.gold,
                      size: 56,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(
                        color: AppColors.white70,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.backgroundDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      onPressed: () => context.read<PrayerCubit>().loadSchedule(
                        forceRefresh: true,
                      ),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text(
                        'Coba Lagi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is PrayerLoaded) {
            return _buildLoadedContent(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadedContent(BuildContext context, PrayerLoaded state) {
    return RefreshIndicator(
      color: AppColors.gold,
      backgroundColor: AppColors.backgroundMid,
      onRefresh: () => context.read<PrayerCubit>().updateLocation(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // ── Top Mosque Header (Dark Amber & Gold Silhouette) ──
            MosqueHeaderBackground(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 26),
                  child: Column(
                    children: [
                      _buildTopNavBar(context),
                      const SizedBox(height: 14),
                      _buildLocationChip(state.locationName),
                      const SizedBox(height: 8),
                      _buildActivePrayerHero(state),
                      const SizedBox(height: 14),
                      _buildHeaderActionButtons(context, state),
                    ],
                  ),
                ),
              ),
            ),

            // ── Floating Date Selector Card (Dark Gold Theme) ──
            Transform.translate(
              offset: const Offset(0, -16),
              child: _buildFloatingDateCard(context, state),
            ),

            // ── Prayer Times List Container ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _buildPrayerList(context, state),
                  const SizedBox(height: 24),

                  // ── Sumber Pengambilan Waktu Sholat (digitalfalak.com) ──
                  _buildSourceAttribution(),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Top App Bar: <- Jadwal Shalat   [Share] [Info] [Settings]
  Widget _buildTopNavBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.white,
            size: 24,
          ),
          onPressed: () {
            if (onBackPressed != null) {
              onBackPressed!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        const SizedBox(width: 4),
        const Expanded(
          child: Text(
            'Jadwal Shalat',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.share_outlined,
            color: AppColors.white70,
            size: 22,
          ),
          tooltip: 'Bagikan Jadwal',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Jadwal Shalat siap dibagikan'),
                backgroundColor: AppColors.backgroundWarm,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
          },
        ),
        IconButton(
          icon: const Icon(
            Icons.info_outline_rounded,
            color: AppColors.white70,
            size: 22,
          ),
          tooltip: 'Informasi Falakiyah',
          onPressed: () => _showFalakInfoDialog(context),
        ),
        IconButton(
          icon: const Icon(
            Icons.settings_outlined,
            color: AppColors.white70,
            size: 22,
          ),
          tooltip: 'Pengaturan Notifikasi',
          onPressed: () => _showSettingsDialog(context),
        ),
      ],
    );
  }

  /// Lokasi: Pin Merah + Nama Daerah
  Widget _buildLocationChip(String locationName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.location_on,
          color: Color(0xFFEF4444), // Pin merah sesuai slide 2
          size: 16,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            locationName,
            style: const TextStyle(
              color: AppColors.white90,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Sholat Aktif / Berikutnya + Hitung Mundur: "Ashar 14:45 WIB", "- 03 : 04 : 16"
  Widget _buildActivePrayerHero(PrayerLoaded state) {
    final next = state.nextPrayer;

    return Column(
      children: [
        Text(
          '${next.name} ${next.time} WIB',
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          next.formattedCountdown,
          style: const TextStyle(
            color: AppColors.goldLight,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.0,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  /// Tombol "Update", "Arah Kiblat", dan "Tes Adzan"
  Widget _buildHeaderActionButtons(BuildContext context, PrayerLoaded state) {
    final isUpdating = state.isUpdatingLocation;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Tombol Update Lokasi
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isUpdating
                ? null
                : () => context.read<PrayerCubit>().updateLocation(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isUpdating)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.gold,
                      ),
                    )
                  else
                    const Icon(
                      Icons.gps_fixed_rounded,
                      color: AppColors.gold,
                      size: 14,
                    ),
                  const SizedBox(width: 6),
                  Text(
                    isUpdating ? 'Memperbarui...' : 'Update',
                    style: TextStyle(
                      color: isUpdating
                          ? AppColors.goldLight
                          : AppColors.white90,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Tombol Arah Kiblat
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _showQiblaDialog(context, state.schedule),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.explore_outlined, color: AppColors.gold, size: 14),
                  SizedBox(width: 5),
                  Text(
                    'Arah Kiblat',
                    style: TextStyle(
                      color: AppColors.white90,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Tombol Tes Adzan
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.surface,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                builder: (ctx) => SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Pilih Simulasi Tes Alarm Adzan',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListTile(
                          leading: const Icon(Icons.wb_twilight_rounded, color: AppColors.gold),
                          title: const Text('Adzan Subuh', style: TextStyle(color: AppColors.white)),
                          subtitle: const Text('Memutar audio raw/shubuh.mp3', style: TextStyle(color: AppColors.white50, fontSize: 12)),
                          onTap: () async {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Memutar simulasi Adzan Subuh (raw/shubuh.mp3)...'),
                                backgroundColor: AppColors.backgroundWarm,
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 3),
                              ),
                            );
                            await PrayerNotificationService().testAdzanAlarmNow(isSubuh: true);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.wb_sunny_rounded, color: AppColors.gold),
                          title: const Text('Adzan Sholat Lainnya (Dzuhur, Ashar, Maghrib, Isya)', style: TextStyle(color: AppColors.white)),
                          subtitle: const Text('Memutar audio raw/adzan.mp3', style: TextStyle(color: AppColors.white50, fontSize: 12)),
                          onTap: () async {
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Memutar simulasi Adzan Umum (raw/adzan.mp3)...'),
                                backgroundColor: AppColors.backgroundWarm,
                                behavior: SnackBarBehavior.floating,
                                duration: Duration(seconds: 3),
                              ),
                            );
                            await PrayerNotificationService().testAdzanAlarmNow(isSubuh: false);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.gold,
                    size: 14,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Tes Adzan',
                    style: TextStyle(
                      color: AppColors.white90,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Floating Date Selector Card: < 7 September 2026 / 25 Rabiul Awal 1448 >
  Widget _buildFloatingDateCard(BuildContext context, PrayerLoaded state) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.gold,
                      size: 28,
                    ),
                    onPressed: () => context.read<PrayerCubit>().previousDay(),
                    tooltip: 'Hari Sebelumnya',
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: state.selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: const ColorScheme.dark(
                                primary: AppColors.gold,
                                onPrimary: AppColors.backgroundDark,
                                surface: AppColors.surface,
                                onSurface: AppColors.white,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null && context.mounted) {
                        context.read<PrayerCubit>().setDate(picked);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                        child: Column(
                          key: ValueKey(
                            '${state.selectedDate.year}_${state.selectedDate.month}_${state.selectedDate.day}',
                          ),
                          children: [
                            Text(
                              DateHelper.formatGregorian(state.selectedDate),
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateHelper.formatHijri(state.selectedDate),
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.gold,
                      size: 28,
                    ),
                    onPressed: () => context.read<PrayerCubit>().nextDay(),
                    tooltip: 'Hari Berikutnya',
                  ),
                ],
              ),
            ),
            if (state.isDateLoading)
              const Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  height: 2.5,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    color: AppColors.gold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// List Jadwal Sholat: Imsak, Subuh, Terbit, Dhuha, Zuhur, Ashar, Maghrib, Isya'
  Widget _buildPrayerList(BuildContext context, PrayerLoaded state) {
    final prayers = state.schedule.prayerItems;
    final nextName = state.nextPrayer.name.toLowerCase();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: Container(
        key: ValueKey(
          'prayer_list_${state.selectedDate.year}_${state.selectedDate.month}_${state.selectedDate.day}',
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.white10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Column(
          children: prayers.map((item) {
            final isHighlighted = item.name.toLowerCase() == nextName;
            final isNotifEnabled = state.enabledNotifications.contains(
              item.name,
            );

            return _buildPrayerItemRow(
              context: context,
              item: item,
              isHighlighted: isHighlighted,
              isNotifEnabled: isNotifEnabled,
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPrayerItemRow({
    required BuildContext context,
    required PrayerItem item,
    required bool isHighlighted,
    required bool isNotifEnabled,
  }) {
    IconData getPrayerIcon(String name) {
      switch (name.toLowerCase()) {
        case 'imsak':
          return Icons.nights_stay_outlined;
        case 'subuh':
          return Icons.wb_twilight_rounded;
        case 'terbit':
          return Icons.wb_sunny_outlined;
        case 'dhuha':
          return Icons.wb_sunny_rounded;
        case 'dzuhur':
          return Icons.light_mode_outlined;
        case 'ashar':
          return Icons.wb_cloudy_outlined;
        case 'maghrib':
          return Icons.wb_twilight_outlined;
        case "isya'":
          return Icons.nightlight_outlined;
        default:
          return Icons.access_time_rounded;
      }
    }

    // Icon tombol notifikasi di sisi kanan
    Widget buildActionIcon() {
      if (item.name.toLowerCase() == 'imsak') {
        // Icon mute/slash
        return const Icon(
          Icons.do_not_disturb_alt_outlined,
          color: AppColors.white30,
          size: 20,
        );
      } else if (item.name.toLowerCase() == 'terbit' ||
          item.name.toLowerCase() == 'dhuha') {
        // Icon bell
        return IconButton(
          icon: Icon(
            isNotifEnabled
                ? Icons.notifications_active_outlined
                : Icons.notifications_none_outlined,
            color: isNotifEnabled ? AppColors.gold : AppColors.white30,
            size: 20,
          ),
          onPressed: () =>
              context.read<PrayerCubit>().toggleNotification(item.name),
        );
      } else {
        // Sholat Fardhu: Speaker / Volume Icon
        return IconButton(
          icon: Icon(
            isNotifEnabled
                ? Icons.volume_up_outlined
                : Icons.volume_off_outlined,
            color: isHighlighted
                ? AppColors.gold
                : (isNotifEnabled ? AppColors.goldLight : AppColors.white30),
            size: 20,
          ),
          onPressed: () =>
              context.read<PrayerCubit>().toggleNotification(item.name),
        );
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isHighlighted
            ? AppColors.gold.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted
            ? Border.all(
                color: AppColors.gold.withValues(alpha: 0.5),
                width: 1.0,
              )
            : null,
      ),
      child: Row(
        children: [
          Icon(
            getPrayerIcon(item.name),
            color: isHighlighted ? AppColors.gold : AppColors.white50,
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              item.name,
              style: TextStyle(
                color: isHighlighted ? AppColors.goldLight : AppColors.white90,
                fontSize: 15,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ),
          Text(
            item.time,
            style: TextStyle(
              color: isHighlighted ? AppColors.gold : AppColors.white,
              fontSize: 15,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 28,
            height: 28,
            child: Center(child: buildActionIcon()),
          ),
        ],
      ),
    );
  }

  /// Sumber pengambilan waktu sholat (digitalfalak.com)
  Widget _buildSourceAttribution() {
    return Center(
      child: InkWell(
        onTap: () async {
          final uri = Uri.parse('https://www.digitalfalak.com/');
          try {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } catch (e) {
            debugPrint('[PrayerScreen] Gagal membuka URL: $e');
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                color: AppColors.white50,
                fontSize: 12,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: 'Sumber pengambilan waktu sholat pada aplikasi suaranabawiy adalah ',
                ),
                TextSpan(
                  text: 'digitalfalak.com',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFalakInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: AppColors.gold),
            SizedBox(width: 10),
            Text(
              'Standar Falakiyah',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perhitungan Jadwal Sholat menggunakan hisab kontemporer berbasis Waktu Setempat (WS) yang ditashih oleh Lembaga Falakiyah Nahdlatul Ulama (LF-PBNU).',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.white70,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Data dilengkapi dengan koreksi koordinat GPS otomatis dan penyesuaian ikhtiyat (pengaman waktu) sesuai kaidah hisab.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.white70,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Mengerti',
              style: TextStyle(color: AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }

  void _showQiblaDialog(BuildContext context, PrayerSchedule schedule) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.explore_outlined, color: AppColors.gold, size: 24),
                SizedBox(width: 10),
                Text(
                  'Informasi Arah Kiblat',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.wb_sunny_outlined,
                    color: AppColors.gold,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Waktu Rashdul Qiblah (Bayangan Kiblat):',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.white70,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${schedule.bayanganQiblat} WIB',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Pada waktu di atas, bayangan benda yang berdiri tegak lurus di bawah sinar matahari mengarah tepat ke arah Kiblat (Ka\'bah).',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.white50,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.backgroundDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Tutup',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        title: const Row(
          children: [
            Icon(Icons.settings_outlined, color: AppColors.gold),
            SizedBox(width: 10),
            Text(
              'Pengaturan Notifikasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ],
        ),
        content: const Text(
          'Ketuk ikon suara/speaker di sebelah kanan masing-masing jadwal sholat untuk mengaktifkan atau mematikan bunyi notifikasi adzan.',
          style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Selesai',
              style: TextStyle(color: AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}
