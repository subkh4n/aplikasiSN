# Technical Architecture

## Folder Structure
- `lib/core/`: Constants, themes, dan utility.
- `lib/data/models/`: Data classes (jika ada metadata stream).
- `lib/data/services/`: `audio_service.dart` (Wrapper untuk just_audio).
- `lib/logic/blocs/`: State management (radio_event, radio_state, radio_bloc).
- `lib/presentation/widgets/`: Komponen kecil (Play button, Logo, dsb).
- `lib/presentation/screens/`: Main screen.

## Audio Service Pattern
- Gunakan **Singleton Pattern** untuk `AudioPlayer`.
- Pastikan audio tetap berjalan di background menggunakan `audio_service` package (opsional tapi disarankan untuk fungsionalitas radio yang benar).

## State Flow
- `RadioBloc` mendengarkan stream state dari `just_audio` (processingState, playing) dan memetakannya ke `RadioState` aplikasi kita.