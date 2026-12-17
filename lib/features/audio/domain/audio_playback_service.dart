import 'audio_state.dart';
import 'reciter_info.dart';

/// Playback contract used by the reader UI. Implementations: JustAudio
/// (production, lib/features/audio/data) and a fake in tests.
///
/// Playback is ayah-by-ayah from the Islamic Network CDN (or downloaded
/// local copies — see AudioDownloadService). No audio is bundled in the app.
abstract interface class AudioPlaybackService {
  Stream<AudioUiState> get states;
  AudioUiState get current;

  /// Plays [surahNumber] starting at [fromAyahIndex] within [ayahNumbers]
  /// (the surah's ayah numbers in order, e.g. [1..286]).
  Future<void> playSurah({
    required int surahNumber,
    required List<int> ayahNumbers,
    required int fromAyahIndex,
    required ReciterInfo reciter,
  });

  Future<void> togglePlayPause();
  Future<void> next();
  Future<void> previous();
  Future<void> setRepeatOne(bool repeat);
  Future<void> setSpeed(double speed);
  Future<void> stop();
  Future<void> dispose();
}
