import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants.dart';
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

/// The main radio screen — redesigned with larger controls and cleaner layout.
class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  int _navIndex = 0;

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
            // ── App Bar ──
            SafeArea(
              bottom: false,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.menu_rounded,
                          color: AppColors.white70, size: 24),
                    ),
                    const Expanded(
                      child: Text(
                        AppConstants.appName,
                        style: AppTextStyles.appBarTitle,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.account_circle_outlined,
                          color: AppColors.white70, size: 24),
                    ),
                  ],
                ),
              ),
            ),

            // ── Main Content ──
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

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

                    const SizedBox(height: 28),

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
                    const Text(
                      AppConstants.programTitle,
                      style: AppTextStyles.programTitle,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    // ── Speaker ──
                    const Text(
                      AppConstants.programSpeaker,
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

                    const SizedBox(height: 20),
                  ],
                ),
              ),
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
