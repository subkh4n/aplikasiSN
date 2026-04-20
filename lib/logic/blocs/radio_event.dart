import 'package:equatable/equatable.dart';

/// Events dispatched to [RadioBloc].
abstract class RadioEvent extends Equatable {
  const RadioEvent();

  @override
  List<Object?> get props => [];
}

/// User pressed the Play button.
class RadioPlayRequested extends RadioEvent {
  const RadioPlayRequested();
}

/// User pressed the Pause button.
class RadioPauseRequested extends RadioEvent {
  const RadioPauseRequested();
}

/// User pressed the Stop button (if applicable).
class RadioStopRequested extends RadioEvent {
  const RadioStopRequested();
}

/// Internal event: the underlying player state changed.
class RadioPlayerStateChanged extends RadioEvent {
  final bool isPlaying;
  final String processingState; // idle | loading | buffering | ready | completed

  const RadioPlayerStateChanged({
    required this.isPlaying,
    required this.processingState,
  });

  @override
  List<Object?> get props => [isPlaying, processingState];
}

/// Internal event: an error occurred in the audio pipeline.
class RadioErrorOccurred extends RadioEvent {
  final String message;

  const RadioErrorOccurred(this.message);

  @override
  List<Object?> get props => [message];
}
