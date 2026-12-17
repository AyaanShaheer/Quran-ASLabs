enum AudioStatus { idle, loading, playing, paused, completed, error }

/// Immutable playback snapshot consumed by the reader mini-player and the
/// Home "Continue listening" card.
class AudioUiState {
  const AudioUiState({
    this.status = AudioStatus.idle,
    this.surahNumber,
    this.ayahNumber,
    this.reciterId,
    this.repeatOne = false,
    this.speed = 1,
    this.position = Duration.zero,
    this.duration,
    this.errorMessage,
  });

  final AudioStatus status;
  final int? surahNumber;
  final int? ayahNumber;
  final String? reciterId;
  final bool repeatOne;
  final double speed;
  final Duration position;
  final Duration? duration;
  final String? errorMessage;

  bool get isPlaying => status == AudioStatus.playing;
  bool get hasTrack => surahNumber != null && ayahNumber != null;

  bool isCurrentAyah(int surah, int ayah) =>
      surahNumber == surah && ayahNumber == ayah;

  AudioUiState copyWith({
    AudioStatus? status,
    int? surahNumber,
    int? ayahNumber,
    String? reciterId,
    bool? repeatOne,
    double? speed,
    Duration? position,
    Duration? duration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AudioUiState(
      status: status ?? this.status,
      surahNumber: surahNumber ?? this.surahNumber,
      ayahNumber: ayahNumber ?? this.ayahNumber,
      reciterId: reciterId ?? this.reciterId,
      repeatOne: repeatOne ?? this.repeatOne,
      speed: speed ?? this.speed,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Where playback last was, persisted across launches for Continue Listening.
class LastPlayed {
  const LastPlayed({
    required this.surahNumber,
    required this.ayahNumber,
    required this.reciterId,
  });

  final int surahNumber;
  final int ayahNumber;
  final String reciterId;
}
