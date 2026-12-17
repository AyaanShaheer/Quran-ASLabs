import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/audio_playback_service.dart';
import '../domain/audio_state.dart';
import '../domain/reciter_info.dart';
import 'reciter_catalog.dart';

/// just_audio-backed playback over per-ayah CDN files (or local downloads).
///
/// Sources are streamed from cdn.islamic.network at the catalog's published
/// bitrates unless a downloaded local file exists (see
/// AudioDownloadService). No audio is bundled in the app binary.
/// Foreground playback only — no background-audio capability is declared
/// until basic playback has been verified on Android and iOS.
class JustAudioPlaybackService implements AudioPlaybackService {
  JustAudioPlaybackService({
    required SharedPreferences preferences,
    this._localPathFor,
    AudioPlayer? player,
  }) : _prefs = preferences,
       _player = player ?? AudioPlayer() {
    _state = _initialState();
    _playerStateSub = _player.playerStateStream.listen(_onPlayerState);
    _indexSub = _player.currentIndexStream.listen(_onIndexChanged);
    _positionSub = _player.positionStream.listen((position) {
      _emit(_state.copyWith(position: position));
    });
    _durationSub = _player.durationStream.listen((duration) {
      if (duration != null) _emit(_state.copyWith(duration: duration));
    });
  }

  final SharedPreferences _prefs;
  final String? Function(String reciterId, int globalAyahNumber)? _localPathFor;
  final AudioPlayer _player;

  final _controller = StreamController<AudioUiState>.broadcast();
  late AudioUiState _state;
  List<int> _ayahNumbers = const [];
  int _surahNumber = 0;

  late final StreamSubscription<PlayerState> _playerStateSub;
  late final StreamSubscription<int?> _indexSub;
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<Duration?> _durationSub;

  static const _lastPlayedKey = 'audio_last_played_v1';

  AudioUiState _initialState() {
    final last = loadLastPlayed(_prefs);
    if (last == null) return const AudioUiState();
    return AudioUiState(
      status: AudioStatus.idle,
      surahNumber: last.surahNumber,
      ayahNumber: last.ayahNumber,
      reciterId: last.reciterId,
    );
  }

  /// Reads the persisted last-played position (null if never played).
  static LastPlayed? loadLastPlayed(SharedPreferences prefs) {
    final raw = prefs.getString(_lastPlayedKey);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return LastPlayed(
        surahNumber: (decoded['surah'] as num).toInt(),
        ayahNumber: (decoded['ayah'] as num).toInt(),
        reciterId: decoded['reciter'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<AudioUiState> get states => _controller.stream;

  @override
  AudioUiState get current => _state;

  @override
  Future<void> playSurah({
    required int surahNumber,
    required List<int> ayahNumbers,
    required int fromAyahIndex,
    required ReciterInfo reciter,
  }) async {
    if (ayahNumbers.isEmpty) return;
    _surahNumber = surahNumber;
    _ayahNumbers = ayahNumbers;
    final clampedIndex = fromAyahIndex.clamp(0, ayahNumbers.length - 1);
    _emit(
      _state.copyWith(
        status: AudioStatus.loading,
        surahNumber: surahNumber,
        ayahNumber: ayahNumbers[clampedIndex],
        reciterId: reciter.identifier,
        position: Duration.zero,
        duration: null,
        clearError: true,
      ),
    );
    _persistLastPlayed(
      surahNumber,
      ayahNumbers[clampedIndex],
      reciter.identifier,
    );
    try {
      final sources = [
        for (final ayahNumber in ayahNumbers)
          _sourceFor(reciter, surahNumber, ayahNumber),
      ];
      await _player.setAudioSources(
        sources,
        initialIndex: clampedIndex,
        initialPosition: Duration.zero,
      );
      await _player.setSpeed(_state.speed);
      await _player.play();
    } catch (e) {
      _emit(_state.copyWith(status: AudioStatus.error, errorMessage: '$e'));
    }
  }

  AudioSource _sourceFor(ReciterInfo reciter, int surahNumber, int ayahNumber) {
    final global = ReciterCatalog.globalAyahNumber(surahNumber, ayahNumber);
    final local = _localPathFor?.call(reciter.identifier, global);
    if (local != null && File(local).existsSync()) {
      return AudioSource.file(local, tag: ayahNumber);
    }
    return AudioSource.uri(reciter.ayahAudioUri(global), tag: ayahNumber);
  }

  @override
  Future<void> togglePlayPause() async {
    if (_state.status == AudioStatus.playing) {
      await _player.pause();
    } else if (_state.hasTrack) {
      await _player.play();
    }
  }

  @override
  Future<void> next() async {
    if (_player.hasNext) await _player.seekToNext();
  }

  @override
  Future<void> previous() async {
    if (_player.position > const Duration(seconds: 3)) {
      await _player.seek(Duration.zero);
    } else if (_player.hasPrevious) {
      await _player.seekToPrevious();
    }
  }

  @override
  Future<void> setRepeatOne(bool repeat) async {
    _emit(_state.copyWith(repeatOne: repeat));
    await _player.setLoopMode(repeat ? LoopMode.one : LoopMode.off);
  }

  @override
  Future<void> setSpeed(double speed) async {
    _emit(_state.copyWith(speed: speed));
    await _player.setSpeed(speed);
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _emit(const AudioUiState());
  }

  @override
  Future<void> dispose() async {
    await _playerStateSub.cancel();
    await _indexSub.cancel();
    await _positionSub.cancel();
    await _durationSub.cancel();
    await _player.dispose();
    await _controller.close();
  }

  void _onPlayerState(PlayerState playerState) {
    final status = switch (playerState.processingState) {
      ProcessingState.loading => AudioStatus.loading,
      ProcessingState.buffering => AudioStatus.loading,
      ProcessingState.ready =>
        playerState.playing ? AudioStatus.playing : AudioStatus.paused,
      ProcessingState.completed => AudioStatus.completed,
      ProcessingState.idle => AudioStatus.idle,
    };
    _emit(_state.copyWith(status: status));
  }

  void _onIndexChanged(int? index) {
    if (index == null || index < 0 || index >= _ayahNumbers.length) return;
    final ayahNumber = _ayahNumbers[index];
    _emit(
      _state.copyWith(
        surahNumber: _surahNumber,
        ayahNumber: ayahNumber,
        position: Duration.zero,
      ),
    );
    final reciterId = _state.reciterId;
    if (reciterId != null) {
      _persistLastPlayed(_surahNumber, ayahNumber, reciterId);
    }
  }

  void _persistLastPlayed(int surah, int ayah, String reciter) {
    _prefs.setString(
      _lastPlayedKey,
      jsonEncode({'surah': surah, 'ayah': ayah, 'reciter': reciter}),
    );
  }

  void _emit(AudioUiState next) {
    _state = next;
    if (!_controller.isClosed) _controller.add(next);
  }
}
