import 'dart:async';

import 'package:quran_sunnah_companion/features/audio/domain/audio_playback_service.dart';
import 'package:quran_sunnah_companion/features/audio/domain/audio_state.dart';
import 'package:quran_sunnah_companion/features/audio/domain/reciter_info.dart';

/// In-memory AudioPlaybackService for widget/unit tests (no platform audio).
class FakeAudioPlaybackService implements AudioPlaybackService {
  FakeAudioPlaybackService({AudioUiState? initial})
    : _state = initial ?? const AudioUiState();

  final _controller = StreamController<AudioUiState>.broadcast();
  AudioUiState _state;
  List<int> _ayahNumbers = const [];
  int _index = 0;

  /// Every playSurah call, for assertions.
  final playCalls = <({int surahNumber, int fromIndex, String reciterId})>[];

  @override
  Stream<AudioUiState> get states => _controller.stream;

  @override
  AudioUiState get current => _state;

  void _emit(AudioUiState next) {
    _state = next;
    if (!_controller.isClosed) _controller.add(next);
  }

  @override
  Future<void> playSurah({
    required int surahNumber,
    required List<int> ayahNumbers,
    required int fromAyahIndex,
    required ReciterInfo reciter,
  }) async {
    _ayahNumbers = ayahNumbers;
    _index = fromAyahIndex.clamp(0, ayahNumbers.length - 1);
    playCalls.add((
      surahNumber: surahNumber,
      fromIndex: _index,
      reciterId: reciter.identifier,
    ));
    _emit(
      _state.copyWith(
        status: AudioStatus.playing,
        surahNumber: surahNumber,
        ayahNumber: _ayahNumbers[_index],
        reciterId: reciter.identifier,
        position: Duration.zero,
        clearError: true,
      ),
    );
  }

  @override
  Future<void> togglePlayPause() async {
    if (!_state.hasTrack) return;
    _emit(
      _state.copyWith(
        status: _state.isPlaying ? AudioStatus.paused : AudioStatus.playing,
      ),
    );
  }

  @override
  Future<void> next() async {
    if (_index < _ayahNumbers.length - 1) {
      _index++;
      _emit(
        _state.copyWith(
          ayahNumber: _ayahNumbers[_index],
          status: AudioStatus.playing,
          position: Duration.zero,
        ),
      );
    } else {
      _emit(_state.copyWith(status: AudioStatus.completed));
    }
  }

  @override
  Future<void> previous() async {
    if (_index > 0) {
      _index--;
      _emit(
        _state.copyWith(
          ayahNumber: _ayahNumbers[_index],
          position: Duration.zero,
        ),
      );
    }
  }

  @override
  Future<void> setRepeatOne(bool repeat) async {
    _emit(_state.copyWith(repeatOne: repeat));
  }

  @override
  Future<void> setSpeed(double speed) async {
    _emit(_state.copyWith(speed: speed));
  }

  @override
  Future<void> stop() async {
    _ayahNumbers = const [];
    _index = 0;
    _emit(const AudioUiState());
  }

  @override
  Future<void> dispose() async {
    if (!_controller.isClosed) await _controller.close();
  }
}
