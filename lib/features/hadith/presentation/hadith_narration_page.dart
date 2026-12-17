import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../bookmarks/presentation/bookmark_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/hadith_models.dart';
import 'hadith_providers.dart';

/// Narration detail: verbatim Arabic, full provenance metadata, and
/// scholarly gradings kept strictly separate (never merged, never invented).
class HadithNarrationPage extends ConsumerWidget {
  const HadithNarrationPage({super.key, required this.narrationId});

  final int narrationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final async = ref.watch(hadithNarrationDetailProvider(narrationId));
    final bookmarked =
        ref.watch(bookmarkedHadithIdsProvider).value ?? const <int>{};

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
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.library_books_outlined,
              title: l10n.awaitingVerificationTitle,
              message: l10n.hadithDatasetPendingBody,
            ),
          );
        }
        final entry = detail.entry;
        final isBookmarked = bookmarked.contains(entry.id);
        final language = settings.selectedTranslationCode;
        final translation = entry.translationFor(language);

        return Scaffold(
          appBar: AppBar(
            title: Text(entry.collectionName),
            actions: [
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? theme.colorScheme.secondary : null,
                ),
                tooltip: l10n.bookmarkHadith,
                onPressed: () => ref
                    .read(bookmarkRepositoryProvider)
                    .toggleHadithBookmark(entry.id),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.shareHadith,
                onPressed: () => _share(entry, translation, language),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Chip(label: Text(entry.reference)),
              const SizedBox(height: AppSpacing.lg),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  entry.arabicText,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: settings.arabicFontSize,
                    height: 1.9,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (translation != null) ...[
                Directionality(
                  textDirection: language == 'ur'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: Text(
                    translation,
                    textAlign: language == 'ur'
                        ? TextAlign.right
                        : TextAlign.left,
                    style: TextStyle(
                      fontSize: settings.translationFontSize,
                      height: 1.55,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.85,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ] else
                SectionCard(
                  child: EmptyState(
                    icon: Icons.translate,
                    title: l10n.translationPending,
                    message: l10n.hadithTranslationPendingNotice,
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              _MetadataCard(entry: entry),
              const SizedBox(height: AppSpacing.lg),
              _GradingsCard(detail: detail),
            ],
          ),
        );
      },
    );
  }

  Future<void> _share(
    HadithNarrationEntry entry,
    String? translation,
    String language,
  ) async {
    final buffer = StringBuffer(entry.arabicText);
    if (translation != null && translation.isNotEmpty) {
      final translator = entry.translatorsByLanguage[language] ?? '';
      buffer
        ..write('\n\n')
        ..write(translation)
        ..write('\nTranslation: ')
        ..write(translator);
    }
    buffer
      ..write('\n\n— ')
      ..write(entry.reference)
      ..write('\nNumbering: ')
      ..write(entry.numberingScheme);
    if (entry.edition != null) {
      buffer
        ..write('\nEdition: ')
        ..write(entry.edition);
    }
    buffer.write(
      '\nArabic text: Open-Hadith-Data (ODbL 1.0) — see LICENSE_NOTICE in app',
    );
    await SharePlus.instance.share(
      ShareParams(text: buffer.toString(), subject: entry.reference),
    );
  }
}

class _MetadataCard extends StatelessWidget {
  const _MetadataCard({required this.entry});

  final HadithNarrationEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.66),
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(l10n.collectionLabel, entry.collectionName),
          row(l10n.referenceLabel, entry.referenceNumber),
          row(l10n.numberingSchemeLabel, entry.numberingScheme),
          if (entry.edition != null) row(l10n.editionLabel, entry.edition!),
        ],
      ),
    );
  }
}

class _GradingsCard extends StatelessWidget {
  const _GradingsCard({required this.detail});

  final HadithNarrationDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: l10n.gradingsLabel),
          if (detail.gradings.isEmpty)
            Text(
              l10n.gradingUnavailable,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            )
          else
            for (final grading in detail.gradings)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      grading.grading,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${grading.scholar} — ${grading.gradingSource}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (grading.edition != null)
                      Text(grading.edition!, style: theme.textTheme.bodySmall),
                    if (grading.notes != null)
                      Text(grading.notes!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
