import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/services/audio_service.dart';
import 'radio_event.dart';
import 'radio_state.dart';

/// [RadioBloc] orchestrates radio streaming by listening to the
/// [AudioPlayerService] and mapping user actions + player state changes
/// into [RadioState] emissions.
class RadioBloc extends Bloc<RadioEvent, RadioState> {
  final AudioPlayerService _audioService;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  RadioBloc({AudioPlayerService? audioService})
      : _audioService = audioService ?? AudioPlayerService(),
        super(const RadioInitial()) {
    // -----------------------------------------------------------------------
    // Register event handlers
    // -----------------------------------------------------------------------
    on<RadioPlayRequested>(_onPlayRequested);
    on<RadioPauseRequested>(_onPauseRequested);
    on<RadioStopRequested>(_onStopRequested);
    on<RadioPlayerStateChanged>(_onPlayerStateChanged);
    on<RadioErrorOccurred>(_onErrorOccurred);

    // -----------------------------------------------------------------------
    // Subscribe to the underlying player state stream and forward changes
    // as internal BLoC events so all logic stays inside the BLoC.
    // -----------------------------------------------------------------------
    _playerStateSubscription =
        _audioService.playerStateStream.listen((playerState) {
      final processingState = playerState.processingState.name;
      final isPlaying = playerState.playing;

      add(RadioPlayerStateChanged(
        isPlaying: isPlaying,
        processingState: processingState,
      ));
    });
  }

  // -------------------------------------------------------------------------
  // Event Handlers
  // -------------------------------------------------------------------------

  /// Handle user pressing Play.
  Future<void> _onPlayRequested(
    RadioPlayRequested event,
    Emitter<RadioState> emit,
  ) async {
    emit(const RadioLoading());
    try {
      // Initialise the source if the player is in idle state.
      if (_audioService.processingState == ProcessingState.idle) {
        await _audioService.init();
      }
      await _audioService.play();
    } catch (e) {
      emit(RadioError('Gagal memutar stream: ${e.toString()}'));
    }
  }

  /// Handle user pressing Pause.
  Future<void> _onPauseRequested(
    RadioPauseRequested event,
    Emitter<RadioState> emit,
  ) async {
    await _audioService.pause();
    emit(const RadioPaused());
  }

  /// Handle user pressing Stop.
  Future<void> _onStopRequested(
    RadioStopRequested event,
    Emitter<RadioState> emit,
  ) async {
    await _audioService.stop();
    emit(const RadioInitial());
  }

  /// Map underlying player state changes to our [RadioState].
  void _onPlayerStateChanged(
    RadioPlayerStateChanged event,
    Emitter<RadioState> emit,
  ) {
    // Log untuk debugging (visible di terminal)
    // ignore: avoid_print
    print('[RadioBloc] playerState → playing: ${event.isPlaying}, '
        'processingState: ${event.processingState}');

    switch (event.processingState) {
      case 'loading':
      case 'buffering':
        emit(const RadioLoading());
        break;
      case 'ready':
        if (event.isPlaying) {
          emit(const RadioPlaying());
        } else {
          emit(const RadioPaused());
        }
        break;
      case 'completed':
      case 'idle':
        if (state is! RadioError) {
          emit(const RadioInitial());
        }
        break;
    }
  }

  /// Handle errors from the audio pipeline.
  void _onErrorOccurred(
    RadioErrorOccurred event,
    Emitter<RadioState> emit,
  ) {
    emit(RadioError(event.message));
  }

  // -------------------------------------------------------------------------
  // Cleanup
  // -------------------------------------------------------------------------

  @override
  Future<void> close() async {
    await _playerStateSubscription?.cancel();
    await _audioService.dispose();
    return super.close();
  }
}
