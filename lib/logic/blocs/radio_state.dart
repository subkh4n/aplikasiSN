import 'package:equatable/equatable.dart';

/// States emitted by [RadioBloc].
abstract class RadioState extends Equatable {
  const RadioState();

  @override
  List<Object?> get props => [];
}

/// Initial state — player has not been initialised yet.
class RadioInitial extends RadioState {
  const RadioInitial();
}

/// The player is loading / buffering the stream.
class RadioLoading extends RadioState {
  const RadioLoading();
}

/// The stream is actively playing.
class RadioPlaying extends RadioState {
  const RadioPlaying();
}

/// The stream is paused.
class RadioPaused extends RadioState {
  const RadioPaused();
}

/// An error occurred (e.g. network issue, unreachable stream URL).
class RadioError extends RadioState {
  final String message;

  const RadioError(this.message);

  @override
  List<Object?> get props => [message];
}
