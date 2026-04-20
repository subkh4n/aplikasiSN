import 'package:just_audio/just_audio.dart';

/// AudioPlayerService — Singleton wrapper around [AudioPlayer] from just_audio.
///
/// This service manages the lifecycle of the audio player and provides
/// a clean API for the BLoC layer to interact with radio streaming.
class AudioPlayerService {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  static final AudioPlayerService _instance = AudioPlayerService._internal();

  factory AudioPlayerService() => _instance;

  AudioPlayerService._internal();

  // ---------------------------------------------------------------------------
  // Audio Player Instance
  // ---------------------------------------------------------------------------
  final AudioPlayer _player = AudioPlayer();

  /// The underlying [AudioPlayer] — exposed read-only for stream listeners.
  AudioPlayer get player => _player;

  // ---------------------------------------------------------------------------
  // Stream URL
  // ---------------------------------------------------------------------------
  /// The radio stream URL. Update this constant if the stream endpoint changes.
  static const String _streamUrl =
      'https://n0a.radiojar.com/4ywdgup3bnzuv?rj-ttl=5&rj-tok=AAABnZkCr3QALpGPr1jZU3WFTA';

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Initialise the audio source. Call once before [play].
  ///
  /// Throws an exception if the stream URL cannot be reached, which should be
  /// caught and mapped to an error state by the BLoC.
  Future<void> init() async {
    await _player.setAudioSource(
      AudioSource.uri(Uri.parse(_streamUrl)),
    );
  }

  /// Start / resume playback.
  Future<void> play() async {
    await _player.play();
  }

  /// Pause playback (keeps the stream connection alive).
  Future<void> pause() async {
    await _player.pause();
  }

  /// Stop playback and release resources.
  Future<void> stop() async {
    await _player.stop();
  }

  /// Release all resources. Call when the app is being disposed.
  Future<void> dispose() async {
    await _player.dispose();
  }

  // ---------------------------------------------------------------------------
  // Reactive Streams — consumed by RadioBloc
  // ---------------------------------------------------------------------------

  /// Emits `true` when audio is playing, `false` otherwise.
  Stream<bool> get playingStream => _player.playingStream;

  /// Emits the current [ProcessingState] (idle, loading, buffering, ready, completed).
  Stream<ProcessingState> get processingStateStream =>
      _player.processingStateStream;

  /// Emits the current [PlayerState] combining playing + processingState.
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  /// Current playing status (synchronous snapshot).
  bool get isPlaying => _player.playing;

  /// Current processing state (synchronous snapshot).
  ProcessingState get processingState => _player.processingState;
}
