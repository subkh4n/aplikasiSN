import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../../core/constants.dart';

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
  static const String _streamUrl = AppConstants.streamUrl;

  // ---------------------------------------------------------------------------
  // Public API
  // ---------------------------------------------------------------------------

  /// Initialise the audio source. Call once before [play].
  ///
  /// Throws an exception if the stream URL cannot be reached, which should be
  /// caught and mapped to an error state by the BLoC.
  Future<void> init({String title = AppConstants.appName, String speaker = ''}) async {
    final mediaItem = MediaItem(
      id: 'suara_nabawiy_stream',
      album: AppConstants.appName,
      title: title,
      artist: speaker,
      artUri: Uri.parse('https://a12.siar.us/static/img/generic_song.jpg'), // Generic image or app logo URL
    );

    final audioSource = AudioSource.uri(
      Uri.parse(_streamUrl),
      tag: mediaItem,
    );

    await _player.setAudioSource(audioSource, preload: false);
  }

  /// Update metadata
  Future<void> updateMetadata({required String title, required String speaker}) async {
    final mediaItem = MediaItem(
      id: 'suara_nabawiy_stream',
      album: AppConstants.appName,
      title: title,
      artist: speaker,
      artUri: Uri.parse('https://a12.siar.us/static/img/generic_song.jpg'),
    );
    
    final audioSource = AudioSource.uri(
      Uri.parse(_streamUrl),
      tag: mediaItem,
    );

    final wasPlaying = _player.playing;
    await _player.setAudioSource(audioSource, preload: false);
    
    if (wasPlaying) {
      await _player.play();
    }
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
