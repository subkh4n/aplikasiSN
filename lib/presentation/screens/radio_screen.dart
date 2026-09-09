import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants.dart';
import '../../data/models/program_schedule.dart';
import '../../data/repositories/schedule_repository.dart';
import '../../data/services/audio_service.dart';
import '../../logic/blocs/radio_bloc.dart';
import '../../logic/blocs/radio_event.dart';
import '../../logic/blocs/radio_state.dart';
import '../../logic/blocs/recording_bloc.dart';
import '../../logic/blocs/recording_state.dart';
import '../widgets/audio_visualizer.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/logo_header.dart';
import '../widgets/play_pause_button.dart';
import '../widgets/record_button.dart';
import '../widgets/volume_button.dart';
import 'prayer_screen.dart';
import 'schedule_menu_screen.dart';
import 'calendar_screen.dart';
import '../../data/services/location_service.dart';
import '../../core/date_helper.dart';
import '../../logic/blocs/prayer_cubit.dart';

/// The main radio screen — redesigned with larger controls and cleaner layout.
class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  int _navIndex = 0;
  final ScheduleRepository _scheduleRepo = ScheduleRepository();
  ProgramItem? _currentProgram;
  Timer? _timer;
  Timer? _clockTimer;
  bool _isLoadingSchedule = true;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _initSchedule();
    _startClockTimer();
  }

  void _startClockTimer() {
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  Future<void> _initSchedule() async {
    await _scheduleRepo.loadSchedules();
    if (mounted) {
      setState(() {
        _isLoadingSchedule = false;
      });
      _updateCurrentProgram();
      
      // Check every minute if the program has changed
      _timer = Timer.periodic(const Duration(minutes: 1), (_) {
        _updateCurrentProgram();
      });
    }
  }

  void _updateCurrentProgram() {
    final newProgram = _scheduleRepo.getCurrentProgram();
    if (_currentProgram?.program != newProgram?.program ||
        _currentProgram?.bersama != newProgram?.bersama) {
      if (mounted) {
        setState(() {
          _currentProgram = newProgram;
        });
        
        // Update background audio metadata
        AudioPlayerService().updateMetadata(
          title: newProgram?.program ?? AppConstants.programTitle,
          speaker: newProgram != null ? 'Bersama ${newProgram.bersama}' : AppConstants.programSpeaker,
        );
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Column(
          children: [
            // ── Main Content ──
            Expanded(
              child: _isLoadingSchedule
                  ? const Center(child: CircularProgressIndicator(color: AppColors.gold))
                  : _navIndex == 1
                      ? PrayerScreen(
                          onBackPressed: () => setState(() => _navIndex = 0),
                        )
                      : _navIndex == 2
                          ? CalendarScreen(
                              onBackPressed: () => setState(() => _navIndex = 0),
                            )
                          : _navIndex == 3
                              ? SafeArea(
                                  bottom: false,
                                  child: ScheduleMenuScreen(
                                    schedules: _scheduleRepo.schedules,
                                    currentProgram: _currentProgram,
                                  ),
                                )
                              : _buildRadioView(),
            ),

            // ── Bottom Nav ──
            BottomNavBar(
              currentIndex: _navIndex,
              onTap: (index) => setState(() => _navIndex = index),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioView() {
    final title = _currentProgram?.program ?? AppConstants.programTitle;
    final speaker = _currentProgram != null
        ? 'Bersama ${_currentProgram!.bersama}'
        : AppConstants.programSpeaker;
    final topPadding = MediaQuery.of(context).padding.top;

    final dateString =
        '${DateHelper.formatGregorian(_currentTime)} / ${DateHelper.formatHijri(_currentTime)}';

    return SingleChildScrollView(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // ── Ornamen Kubah Masjid dengan Info Sholat Terpadu di Bawah Lengkungan ──
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // 1. Gambar ornamen kubah masjid utuh dengan transisi bawah halus (menyamarkan batas)
              Padding(
                padding: EdgeInsets.only(top: topPadding, left: 8, right: 8),
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black,
                        Colors.black,
                        Color(0xD9000000),
                        Color(0x4D000000),
                        Colors.transparent,
                      ],
                      stops: [0.0, 0.72, 0.84, 0.93, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: AspectRatio(
                    aspectRatio: 1024 / 683,
                    child: Image.asset(
                      'assets/images/header_ornament.jpg',
                      width: double.infinity,
                      fit: BoxFit.fitWidth,
                      alignment: Alignment.topCenter,
                    ),
                  ),
                ),
              ),

              // 2. Info Sholat & Lokasi (Tersinkronisasi 100% dengan Page Prayer via PrayerCubit)
              BlocBuilder<PrayerCubit, PrayerState>(
                builder: (context, prayerState) {
                  String cityName = LocationService.defaultCity;
                  String prayerName = 'Zuhur';
                  String prayerTime = '--:--';
                  String countdown = '- 00 : 00 : 00';

                  if (prayerState is PrayerLoaded) {
                    cityName = prayerState.locationName;
                    final rawPrayerName = prayerState.nextPrayer.name;
                    prayerName = rawPrayerName == 'Dzuhur' ? 'Zuhur' : rawPrayerName;
                    prayerTime = prayerState.nextPrayer.time;
                    countdown = prayerState.nextPrayer.formattedCountdown;
                  }

                  return Positioned(
                    bottom: 50,
                    left: 20,
                    right: 20,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 1. Jadwal Sholat Berikutnya (Contoh: Zuhur 11:30 WIB)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$prayerName $prayerTime',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'WIB',
                              style: TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 3),

                        // 2. Countdown Live (- 01 : 24 : 06)
                        Text(
                          countdown,
                          style: const TextStyle(
                            color: AppColors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.6,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 4),

                        // 3. Tanggal Masehi / Tanggal Hijriah
                        Text(
                          dateString,
                          style: const TextStyle(
                            color: AppColors.white50,
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.2,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 5),

                        // 4. Lokasi & (Ganti) - Di bagian bawah kubah yang paling lebar agar muat nama desa/kecamatan panjang
                        GestureDetector(
                          onTap: () {
                            // Berpindah ke tab Sholat (index 1) untuk ganti/detail lokasi
                            setState(() => _navIndex = 1);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Color(0xFFE53935),
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  cityName,
                                  style: const TextStyle(
                                    color: AppColors.white90,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                '(Ganti)',
                                style: TextStyle(
                                  color: Color(0xFF4DB6AC),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),

          // ── Radio Screen Content (Diangkat ke atas agar pas dan mengisi ruang di bawah kubah) ──
          Transform.translate(
            offset: const Offset(0, -28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
              children: [
                // ── Logo with circular animation ──
                BlocBuilder<RadioBloc, RadioState>(
                  buildWhen: (prev, curr) =>
                      (prev is RadioPlaying) != (curr is RadioPlaying),
                  builder: (context, state) {
                    return LogoHeader(
                      isPlaying: state is RadioPlaying,
                    );
                  },
                ),

                const SizedBox(height: 24),

          // ── Live Streaming Badge ──
          BlocBuilder<RadioBloc, RadioState>(
            builder: (context, state) {
              final isLive = state is RadioPlaying;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isLive
                          ? AppColors.liveGreen
                          : AppColors.white30,
                      boxShadow: isLive
                          ? [
                              BoxShadow(
                                color: AppColors.liveGreen
                                    .withValues(alpha: 0.5),
                                blurRadius: 6,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LIVE STREAMING',
                    style: AppTextStyles.liveLabel,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 16),

          // ── Program Title ──
          Text(
            title,
            style: AppTextStyles.programTitle,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // ── Speaker ──
          Text(
            speaker,
            style: AppTextStyles.programSpeaker,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 28),

          // ── Audio Visualizer (above controls) ──
          BlocBuilder<RadioBloc, RadioState>(
            buildWhen: (prev, curr) =>
                (prev is RadioPlaying) != (curr is RadioPlaying),
            builder: (context, state) {
              return AudioVisualizer(
                isActive: state is RadioPlaying,
              );
            },
          ),

          const SizedBox(height: 24),

          // ── Controls Row: Volume | Play/Stop | Record ──
          BlocBuilder<RadioBloc, RadioState>(
            builder: (context, state) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Volume button
                  const VolumeButton(),

                  const SizedBox(width: 28),

                  // Main play/stop button
                  PlayPauseButton(
                    status: _mapStateToStatus(state),
                    onPressed: () =>
                        _onPlayPausePressed(context, state),
                  ),

                  const SizedBox(width: 28),

                  // Record button
                  const RecordButton(),
                ],
              );
            },
          ),

          const SizedBox(height: 12),

          // ── Status Text ──
          BlocBuilder<RadioBloc, RadioState>(
            builder: (context, state) {
              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _statusLabel(state),
                  key: ValueKey(state.runtimeType),
                  style: state is RadioError
                      ? AppTextStyles.errorText
                      : AppTextStyles.statusText,
                  textAlign: TextAlign.center,
                ),
              );
            },
          ),

          // ── Recording indicator ──
          BlocBuilder<RecordingBloc, RecordingState>(
            builder: (context, state) {
              if (state is! RecordingInProgress) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.redAccent,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Sedang merekam...',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ── Retry Button ──
          BlocBuilder<RadioBloc, RadioState>(
            builder: (context, state) {
              if (state is! RadioError) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton.icon(
                  onPressed: () {
                    context
                        .read<RadioBloc>()
                        .add(const RadioPlayRequested());
                  },
                  icon: const Icon(Icons.refresh_rounded,
                      color: AppColors.gold),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(color: AppColors.gold),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }

  // ── Helpers ──
  PlaybackStatus _mapStateToStatus(RadioState state) {
    if (state is RadioPlaying) return PlaybackStatus.playing;
    if (state is RadioLoading) return PlaybackStatus.loading;
    if (state is RadioPaused) return PlaybackStatus.paused;
    if (state is RadioError) return PlaybackStatus.error;
    return PlaybackStatus.initial;
  }

  void _onPlayPausePressed(BuildContext context, RadioState state) {
    final bloc = context.read<RadioBloc>();
    if (state is RadioPlaying) {
      bloc.add(const RadioStopRequested());
    } else {
      bloc.add(const RadioPlayRequested());
    }
  }

  String _statusLabel(RadioState state) {
    if (state is RadioPlaying) return 'Sedang Memutar';
    if (state is RadioLoading) return 'Menghubungkan...';
    if (state is RadioPaused) return 'Dijeda';
    if (state is RadioError) return state.message;
    return 'Ketuk untuk memutar';
  }
}
