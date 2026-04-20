import 'package:equatable/equatable.dart';

import '../../data/models/recording_model.dart';

/// States emitted by [RecordingBloc].
abstract class RecordingState extends Equatable {
  const RecordingState();

  @override
  List<Object?> get props => [];
}

/// Initial state — no recording in progress.
class RecordingInitial extends RecordingState {
  const RecordingInitial();
}

/// Audio recording is in progress.
class RecordingInProgress extends RecordingState {
  final String filePath;
  final DateTime startedAt;

  const RecordingInProgress({
    required this.filePath,
    required this.startedAt,
  });

  @override
  List<Object?> get props => [filePath, startedAt];
}

/// Recording has been saved successfully.
class RecordingSaved extends RecordingState {
  final String message;

  const RecordingSaved(this.message);

  @override
  List<Object?> get props => [message];
}

/// All saved recordings have been loaded.
class RecordingsLoaded extends RecordingState {
  final List<Recording> recordings;

  const RecordingsLoaded(this.recordings);

  @override
  List<Object?> get props => [recordings];
}

/// An error occurred during recording.
class RecordingError extends RecordingState {
  final String message;

  const RecordingError(this.message);

  @override
  List<Object?> get props => [message];
}
