import 'package:equatable/equatable.dart';

/// Events dispatched to [RecordingBloc].
abstract class RecordingEvent extends Equatable {
  const RecordingEvent();

  @override
  List<Object?> get props => [];
}

/// User pressed the record button to start capturing audio.
class RecordingStartRequested extends RecordingEvent {
  const RecordingStartRequested();
}

/// User pressed the record button again to stop capturing.
class RecordingStopRequested extends RecordingEvent {
  const RecordingStopRequested();
}

/// Load saved recordings from the database.
class RecordingsLoadRequested extends RecordingEvent {
  const RecordingsLoadRequested();
}

/// Delete a recording by ID.
class RecordingDeleteRequested extends RecordingEvent {
  final int recordingId;
  const RecordingDeleteRequested(this.recordingId);

  @override
  List<Object?> get props => [recordingId];
}
