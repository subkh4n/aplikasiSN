import 'package:just_audio/just_audio.dart';

void main() {
  final player = AudioPlayer();
  player.setAudioSources([AudioSource.uri(Uri.parse('https://example.com'))]);
}
