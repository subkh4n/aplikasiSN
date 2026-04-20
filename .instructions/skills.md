# Agent Skills & Implementation Guide

## 1. Audio Streaming Logic
Agen harus mampu mengonfigurasi `just_audio` untuk buffer yang efisien.
- Skill: Mengatur metadata ICY (Title/Artist) dari stream jika tersedia.
- Skill: Implementasi `AudioSource.uri` untuk source streaming.

## 2. BLoC Pattern Mapping
Agen harus memetakan interaksi UI ke event BLoC:
- `RadioEvent.Play`: Memanggil `_audioPlayer.play()`.
- `RadioEvent.Pause`: Memanggil `_audioPlayer.pause()`.
- `RadioState.Playing`: Menampilkan tombol Pause.
- `RadioState.Loading`: Menampilkan CircularProgressIndicator di dalam tombol.

## 3. UI Implementation
- Skill: Membuat background `BoxDecoration` dengan `LinearGradient`.
- Skill: Implementasi `Glassmorphism` atau desain minimalis pada kontrol audio.
- Skill: Responsifitas untuk berbagai ukuran layar smartphone.

## 4. Maintenance & Debugging
- Skill: Logging state change pada BLoC untuk mempermudah debugging via terminal Claude Code.