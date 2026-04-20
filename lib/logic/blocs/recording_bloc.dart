import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../data/models/recording_model.dart';
import '../../data/services/recording_db_service.dart';
import '../../data/services/recording_service.dart';
import 'recording_event.dart';
import 'recording_state.dart';

/// [RecordingBloc] manages audio recording lifecycle and database persistence.
class RecordingBloc extends Bloc<RecordingEvent, RecordingState> {
  final RecordingService _recordingService;
  final RecordingDbService _dbService;

  String? _currentFilePath;

  RecordingBloc({
    RecordingService? recordingService,
    RecordingDbService? dbService,
  })  : _recordingService = recordingService ?? RecordingService(),
        _dbService = dbService ?? RecordingDbService(),
        super(const RecordingInitial()) {
    on<RecordingStartRequested>(_onStartRequested);
    on<RecordingStopRequested>(_onStopRequested);
    on<RecordingsLoadRequested>(_onLoadRequested);
    on<RecordingDeleteRequested>(_onDeleteRequested);
  }

  /// Start recording audio from the microphone.
  Future<void> _onStartRequested(
    RecordingStartRequested event,
    Emitter<RecordingState> emit,
  ) async {
    try {
      final filePath = await _recordingService.startRecording();
      _currentFilePath = filePath;
      emit(RecordingInProgress(
        filePath: filePath,
        startedAt: DateTime.now(),
      ));
    } catch (e) {
      emit(RecordingError(e.toString()));
    }
  }

  /// Stop recording, save to database.
  Future<void> _onStopRequested(
    RecordingStopRequested event,
    Emitter<RecordingState> emit,
  ) async {
    try {
      final durationMs = await _recordingService.stopRecording();
      final now = DateTime.now();
      final name = 'Rekaman ${DateFormat('dd MMM yyyy HH:mm').format(now)}';

      final recording = Recording(
        filePath: _currentFilePath ?? '',
        name: name,
        durationMs: durationMs,
        createdAt: now,
      );

      await _dbService.insertRecording(recording);
      _currentFilePath = null;

      emit(RecordingSaved('Rekaman disimpan: $name'));

      // Auto-transition back to initial after a moment
      await Future.delayed(const Duration(seconds: 2));
      emit(const RecordingInitial());
    } catch (e) {
      emit(RecordingError('Gagal menyimpan rekaman: ${e.toString()}'));
    }
  }

  /// Load all saved recordings from the database.
  Future<void> _onLoadRequested(
    RecordingsLoadRequested event,
    Emitter<RecordingState> emit,
  ) async {
    try {
      final recordings = await _dbService.getAllRecordings();
      emit(RecordingsLoaded(recordings));
    } catch (e) {
      emit(RecordingError('Gagal memuat rekaman: ${e.toString()}'));
    }
  }

  /// Delete a recording from the database.
  Future<void> _onDeleteRequested(
    RecordingDeleteRequested event,
    Emitter<RecordingState> emit,
  ) async {
    try {
      await _dbService.deleteRecording(event.recordingId);
      // Reload after delete
      add(const RecordingsLoadRequested());
    } catch (e) {
      emit(RecordingError('Gagal menghapus rekaman: ${e.toString()}'));
    }
  }

  @override
  Future<void> close() async {
    await _recordingService.dispose();
    return super.close();
  }
}
