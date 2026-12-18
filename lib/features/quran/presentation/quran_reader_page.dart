import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/ayah_block.dart';
import '../../../core/widgets/empty_state.dart';
import '../../audio/domain/audio_state.dart';
import '../../audio/presentation/audio_providers.dart';
import '../../bookmarks/presentation/bookmark_providers.dart';
import '../../reading_progress/presentation/reading_progress_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/quran_models.dart';
import 'quran_providers.dart';

/// Quran reader for one surah (optionally opened at a juz start or ayah).
///
/// Lazy list (ScrollablePositionedList): only visible ayahs are built, so
/// long surahs scroll smoothly; opening positions via initialScrollIndex
/// and follows audio playback. Shows verbatim Arabic plus the selected
/// translation, with per-ayah bookmark / explicit mark-read / note /
/// share. Opening records position only — progress counts change solely
/// via the explicit mark-read action.
class QuranReaderPage extends ConsumerStatefulWidget {
  const QuranReaderPage({
    super.key,
    this.surahNumber,
    this.initialAyah = 1,
    this.juzNumber,
  }) : assert(surahNumber != null || juzNumber != null);

  final int? surahNumber;
  final int initialAyah;

  /// When set, the reader opens the surah containing this juz's start.
  final int? juzNumber;

  @override
  ConsumerState<QuranReaderPage> createState() => _QuranReaderPageState();
}

class _QuranReaderPageState extends ConsumerState<QuranReaderPage> {
  final _itemScrollController = ItemScrollController();
  final _itemPositionsListener = ItemPositionsListener.create();
  int? _positionedForAyah;
  int? _loadedSurahNumber;
  List<int> _loadedAyahNumbers = const [];
  ProviderSubscription<AsyncValue<AudioUiState>>? _audioSub;

  @override
  void initState() {
    super.initState();
    _audioSub = ref.listenManual<AsyncValue<AudioUiState>>(audioStateProvider, (
      prev,
      next,
    ) {
      final state = next.value;
      if (state == null ||
          !state.isPlaying ||
          state.surahNumber != _loadedSurahNumber) {
        return;
      }
      if (prev?.value?.ayahNumber == state.ayahNumber &&
          prev?.value?.surahNumber == state.surahNumber) {
        return;
      }
      final ayahNumber = state.ayahNumber;
      if (ayahNumber == null) return;
      final index = _loadedAyahNumbers.indexOf(ayahNumber);
      if (index < 0) return;
      _itemScrollController.scrollTo(
        index: index + 1, // +1 for the header item
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.05,
      );
    });
  }

  @override
  void dispose() {
    _audioSub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = ref.watch(appSettingsProvider);
    final language = settings.selectedTranslationCode;

    final AsyncValue<({SurahDetail detail, int startAyah})?> async;
    if (widget.juzNumber != null) {
      async = ref
          .watch(juzDetailProvider(widget.juzNumber!))
          .whenData(
            (v) =>
                v == null ? null : (detail: v.detail, startAyah: v.startAyah),
          );
    } else {
      async = ref
          .watch(surahDetailProvider(widget.surahNumber!))
          .whenData(
            (v) =>
                v == null ? null : (detail: v, startAyah: widget.initialAyah),
          );
    }

    final bookmarkedIds =
        ref.watch(bookmarkedAyahIdsProvider).value ?? const <int>{};
    final audioState =
        ref.watch(audioStateProvider).value ?? const AudioUiState();
    final notes = ref.watch(ayahNotesProvider).value ?? const <int, String>{};

    return async.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.error_outline,
          title: l10n.dataLoadError,
          message: '$e',
        ),
      ),
      data: (value) {
        if (value == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.menu_book_outlined,
              title: l10n.awaitingVerificationTitle,
              message: l10n.quranDatasetPendingBody,
            ),
          );
        }
        final detail = value.detail;
        final surah = detail.surah;
        _loadedSurahNumber = surah.number;
        _loadedAyahNumbers = [for (final a in detail.ayahs) a.ayahNumber];
        final marked =
            ref.watch(markedAyahNumbersProvider(surah.number)).value ??
            const <int>{};

        _schedulePositioning(surah.number, value.startAyah);
        final startIndex = (value.startAyah - 1).clamp(
          0,
          detail.ayahs.isEmpty ? 0 : detail.ayahs.length - 1,
        );

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(surah.nameArabic),
                Text(
                  surah.displayName,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: l10n.search,
                onPressed: () => context.push('/search'),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ScrollablePositionedList.builder(
                  itemScrollController: _itemScrollController,
                  itemPositionsListener: _itemPositionsListener,
                  initialScrollIndex: startIndex + 1,
                  initialAlignment: 0,
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                  itemCount: detail.ayahs.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _SurahHeader(
                        surah: surah,
                        arabicFontSize: settings.arabicFontSize,
                        onPlaySurah: () => _playFrom(detail, 0),
                        onDownloadSurah: () => _downloadSurah(detail),
                      );
                    }
                    final ayah = detail.ayahs[index - 1];
                    return GestureDetector(
                      onTap: () => _recordOpened(surah.number, ayah.ayahNumber),
                      child: AyahBlock(
                        arabicText: ayah.arabicText,
                        translationText: settings.arabicOnlyReading
                            ? null
                            : ayah.translationFor(language),
                        reference: ayah.reference,
                        juzNumber: ayah.juzNumber,
                        translationIsRtl: language == 'ur',
                        arabicFontSize: settings.arabicFontSize,
                        translationFontSize: settings.translationFontSize,
                        isBookmarked: bookmarkedIds.contains(ayah.id),
                        isMarkedRead: marked.contains(ayah.ayahNumber),
                        hasNote: (notes[ayah.id] ?? '').trim().isNotEmpty,
                        onBookmark: () => ref
                            .read(bookmarkRepositoryProvider)
                            .toggleAyahBookmark(ayah.id),
                        onToggleMarkedRead: () => ref
                            .read(readingProgressRepositoryProvider)
                            .setExplicitlyMarked(
                              surah.number,
                              ayah.ayahNumber,
                              !marked.contains(ayah.ayahNumber),
                            ),
                        onNote: () => _showNoteDialog(
                          ayahId: ayah.id,
                          initialNote: notes[ayah.id] ?? '',
                        ),
                        onShare: () => _shareAyah(surah, ayah, language),
                        isAudioPlaying:
                            audioState.isPlaying &&
                            audioState.isCurrentAyah(
                              surah.number,
                              ayah.ayahNumber,
                            ),
                        onPlayAudio: () => _onPlayAyahPressed(
                          detail,
                          ayah.ayahNumber,
                          audioState,
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (audioState.hasTrack) _AudioMiniBar(state: audioState),
            ],
          ),
        );
      },
    );
  }

  void _onPlayAyahPressed(
    SurahDetail detail,
    int ayahNumber,
    AudioUiState audioState,
  ) {
    final service = ref.read(audioPlaybackServiceProvider);
    if (audioState.isCurrentAyah(detail.surah.number, ayahNumber) &&
        audioState.hasTrack) {
      service.togglePlayPause();
      return;
    }
    final index = detail.ayahs.indexWhere((a) => a.ayahNumber == ayahNumber);
    if (index >= 0) _playFrom(detail, index);
  }

  void _playFrom(SurahDetail detail, int fromIndex) {
    final reciter = ref.read(selectedReciterProvider);
    ref
        .read(audioPlaybackServiceProvider)
        .playSurah(
          surahNumber: detail.surah.number,
          ayahNumbers: [for (final a in detail.ayahs) a.ayahNumber],
          fromAyahIndex: fromIndex,
          reciter: reciter,
        );
  }

  Future<void> _downloadSurah(SurahDetail detail) async {
    final l10n = context.l10n;
    final reciter = ref.read(selectedReciterProvider);
    final downloadService = ref.read(audioDownloadServiceProvider);
    final progress = ValueNotifier<int>(0);
    final future = downloadService.downloadSurah(
      reciter: reciter,
      surahNumber: detail.surah.number,
      ayahNumbers: [for (final a in detail.ayahs) a.ayahNumber],
      onProgress: (done, _) => progress.value = done,
    );
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _DownloadProgressDialog(
        future: future,
        progress: progress,
        total: detail.ayahs.length,
      ),
    );
    final downloadResult = await future;
    progress.dispose();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          downloadResult.failedGlobalNumbers.isEmpty
              ? l10n.downloadComplete
              : '${l10n.downloadComplete} '
                    '(${downloadResult.failedGlobalNumbers.length} '
                    '${l10n.failedAyahs})',
        ),
      ),
    );
  }

  void _schedulePositioning(int surahNumber, int startAyah) {
    if (_positionedForAyah == startAyah) return;
    _positionedForAyah = startAyah;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(readingProgressRepositoryProvider)
          .recordOpened(surahNumber, startAyah);
    });
  }

  void _recordOpened(int surahNumber, int ayahNumber) {
    ref
        .read(readingProgressRepositoryProvider)
        .recordOpened(surahNumber, ayahNumber);
  }

  Future<void> _showNoteDialog({
    required int ayahId,
    required String initialNote,
  }) async {
    final l10n = context.l10n;
    var text = initialNote;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(initialNote.trim().isEmpty ? l10n.addNote : l10n.editNote),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: TextEditingController(text: initialNote),
              autofocus: true,
              maxLines: 5,
              decoration: InputDecoration(hintText: l10n.noteHint),
              onChanged: (value) => text = value,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.noteSavedPrivate,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          if (initialNote.trim().isNotEmpty)
            TextButton(
              onPressed: () async {
                await ref
                    .read(bookmarkRepositoryProvider)
                    .saveAyahNote(ayahId, '');
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(false);
                }
              },
              child: Text(l10n.deleteNote),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.saveNote),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref.read(bookmarkRepositoryProvider).saveAyahNote(ayahId, text);
    }
  }

  Future<void> _shareAyah(
    SurahSummary surah,
    AyahEntry ayah,
    String language,
  ) async {
    final translation =
        ayah.translationFor(language) ?? ayah.translationFor('en') ?? '';
    final translator =
        ayah.translatorsByLanguage[language] ??
        ayah.translatorsByLanguage['en'] ??
        '';
    final text =
        '''
${ayah.arabicText}

$translation

— ${surah.displayName} (${ayah.reference})
Translation: $translator
Arabic text: Tanzil Project (tanzil.net), CC-BY 3.0 (verbatim)
''';
    await SharePlus.instance.share(
      ShareParams(text: text, subject: ayah.reference),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({
    required this.surah,
    required this.arabicFontSize,
    required this.onPlaySurah,
    required this.onDownloadSurah,
  });

  final SurahSummary surah;
  final double arabicFontSize;
  final VoidCallback onPlaySurah;
  final VoidCallback onDownloadSurah;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Column(
        children: [
          Text(
            surah.nameArabic,
            style: TextStyle(
              fontSize: arabicFontSize + 6,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${surah.displayName}'
            '${surah.nameEnglish != null && surah.nameEnglish != surah.displayName ? ' · ${surah.nameEnglish}' : ''}',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
          Text(
            [
              l10n.surahTitle(surah.number),
              l10n.ayahCountLabel(surah.ayahCount),
              if (surah.revelationType != null) surah.revelationType!,
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
            ),
          ),
          if (surah.bismillahText != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                surah.bismillahText!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: arabicFontSize,
                  height: 1.9,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Divider(color: theme.colorScheme.secondary.withValues(alpha: 0.6)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: onPlaySurah,
                icon: const Icon(Icons.play_arrow),
                label: Text(l10n.playSurah),
              ),
              IconButton.outlined(
                onPressed: onDownloadSurah,
                icon: const Icon(Icons.download_outlined),
                tooltip: l10n.downloadSurah,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AudioMiniBar extends ConsumerWidget {
  const _AudioMiniBar({required this.state});

  final AudioUiState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final service = ref.read(audioPlaybackServiceProvider);
    final theme = Theme.of(context);
    final reciter = ref.watch(selectedReciterProvider);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 4,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${l10n.surahTitle(state.surahNumber ?? 0)} · '
                      '${state.surahNumber}:${state.ayahNumber}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      reciter.englishName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.66,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  state.repeatOne ? Icons.repeat_one : Icons.repeat,
                  color: state.repeatOne ? theme.colorScheme.primary : null,
                ),
                tooltip: l10n.repeatAyah,
                onPressed: () => service.setRepeatOne(!state.repeatOne),
              ),
              PopupMenuButton<double>(
                icon: const Icon(Icons.speed),
                tooltip: l10n.playbackSpeed,
                onSelected: service.setSpeed,
                itemBuilder: (context) => [
                  for (final speed in const [0.75, 1.0, 1.25, 1.5])
                    PopupMenuItem(
                      value: speed,
                      child: Text(
                        '${speed}x${speed == state.speed ? ' ●' : ''}',
                      ),
                    ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.skip_previous),
                onPressed: service.previous,
              ),
              IconButton(
                icon: Icon(
                  state.isPlaying ? Icons.pause : Icons.play_arrow,
                  size: 32,
                ),
                tooltip: state.isPlaying ? l10n.pauseAyah : l10n.playAyah,
                onPressed: service.togglePlayPause,
              ),
              IconButton(
                icon: const Icon(Icons.skip_next),
                onPressed: service.next,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: service.stop,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DownloadProgressDialog extends StatefulWidget {
  const _DownloadProgressDialog({
    required this.future,
    required this.progress,
    required this.total,
  });

  final Future<Object> future;
  final ValueNotifier<int> progress;
  final int total;

  @override
  State<_DownloadProgressDialog> createState() =>
      _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
  @override
  void initState() {
    super.initState();
    widget.future.then((_) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.downloadingAudio),
      content: ValueListenableBuilder<int>(
        valueListenable: widget.progress,
        builder: (context, done, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: widget.total == 0 ? null : done / widget.total,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('$done / ${widget.total}'),
          ],
        ),
      ),
    );
  }
}
