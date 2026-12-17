import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/presentation/settings_providers.dart';
import '../domain/audio_playback_service.dart';
import '../domain/audio_state.dart';
import '../domain/reciter_info.dart';
import '../data/audio_download_service.dart';
import '../data/reciter_catalog.dart';

/// Overridden in main() with the real (just_audio) service; tests override
/// with a fake. Never construct an AudioPlayer in widgets.
final audioPlaybackServiceProvider = Provider<AudioPlaybackService>(
  (ref) => throw UnimplementedError(
    'audioPlaybackServiceProvider must be overridden in main() or tests',
  ),
);

/// Overridden in main() with a documents-directory-backed service.
final audioDownloadServiceProvider = Provider<AudioDownloadService>(
  (ref) => throw UnimplementedError(
    'audioDownloadServiceProvider must be overridden in main() or tests',
  ),
);

final audioStateProvider = StreamProvider<AudioUiState>(
  (ref) => ref.watch(audioPlaybackServiceProvider).states,
);

/// The reciter selected in Settings (falls back to the catalog default).
final selectedReciterProvider = Provider<ReciterInfo>((ref) {
  final reciterId = ref.watch(appSettingsProvider).selectedReciterId;
  return ReciterCatalog.reciterById(reciterId);
});
