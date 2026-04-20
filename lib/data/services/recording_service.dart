import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:intl/intl.dart';

/// Service that handles audio recording via the device microphone.
class RecordingService {
  static final RecordingService _instance = RecordingService._internal();
  factory RecordingService() => _instance;
  RecordingService._internal();

  final AudioRecorder _recorder = AudioRecorder();
  DateTime? _recordingStartTime;

  /// Whether the recorder is currently active.
  Future<bool> get isRecording => _recorder.isRecording();

  /// Request microphone permission. Returns `true` if granted.
  Future<bool> requestPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /// Start recording to a new file. Returns the output file path.
  ///
  /// Throws if permission is not granted or recorder fails.
  Future<String> startRecording() async {
    final hasPermission = await requestPermission();
    if (!hasPermission) {
      throw Exception('Izin mikrofon diperlukan untuk merekam.');
    }

    final dir = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final filePath = '${dir.path}/recording_$timestamp.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        bitRate: 128000,
      ),
      path: filePath,
    );

    _recordingStartTime = DateTime.now();
    return filePath;
  }

  /// Stop the current recording. Returns duration in milliseconds.
  Future<int> stopRecording() async {
    await _recorder.stop();
    final duration = _recordingStartTime != null
        ? DateTime.now().difference(_recordingStartTime!).inMilliseconds
        : 0;
    _recordingStartTime = null;
    return duration;
  }

  /// Release resources.
  Future<void> dispose() async {
    await _recorder.dispose();
  }
}
