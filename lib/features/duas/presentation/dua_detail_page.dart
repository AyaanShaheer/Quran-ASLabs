import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../bookmarks/presentation/bookmark_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import 'dua_labels.dart';
import 'duas_providers.dart';

/// One dua: verbatim Quran verses (Arabic + selected translation) with
/// category and exact source reference. Bookmarking uses the shared
/// bookmarks table with content type 'dua'.
class DuaDetailPage extends ConsumerWidget {
  const DuaDetailPage({super.key, required this.duaId});

  final int duaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final language = settings.selectedTranslationCode;
    final async = ref.watch(duaDetailProvider(duaId));
    final bookmarkedDuaIds =
        ref.watch(bookmarkedDuaIdsProvider).value ?? const <int>{};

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
              icon: Icons.volunteer_activism_outlined,
              title: l10n.duasTitle,
              message: l10n.noResultsFound,
            ),
          );
        }
        final entry = detail.entry;
        final isBookmarked = bookmarkedDuaIds.contains(entry.id);
        final translationName = language == 'ur'
            ? 'Fateh Muhammad Jalandhry'
            : 'Saheeh International';

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.duasTitle),
            actions: [
              IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? theme.colorScheme.secondary : null,
                ),
                tooltip: l10n.bookmarkDua,
                onPressed: () => ref
                    .read(bookmarkRepositoryProvider)
                    .toggleDuaBookmark(entry.id),
              ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.shareDua,
                onPressed: () => _share(detail, language),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  Chip(
                    avatar: Icon(duaCategoryIcon(entry.category), size: 16),
                    label: Text(duaCategoryLabel(l10n, entry.category)),
                  ),
                  Chip(label: Text('Quran ${entry.reference}')),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              for (final ayah in detail.ayahs) ...[
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    ayah.arabicText,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: settings.arabicFontSize,
                      height: 1.9,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (!settings.arabicOnlyReading) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.translation,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final ayah in detail.ayahs) ...[
                  Directionality(
                    textDirection: language == 'ur'
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    child: Text(
                      ayah.translationFor(language) ?? '',
                      textAlign: language == 'ur'
                          ? TextAlign.right
                          : TextAlign.left,
                      style: TextStyle(
                        fontSize: settings.translationFontSize,
                        height: 1.55,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.referenceLabel}: Quran ${entry.reference}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      detail.surahDisplayName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Tanzil Uthmani (CC-BY 3.0) · $translationName',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.66,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        );
      },
    );
  }

  Future<void> _share(DuaDetail detail, String language) async {
    final entry = detail.entry;
    final buffer = StringBuffer(
      detail.ayahs.map((a) => a.arabicText).join('\n'),
    );
    final translations = [
      for (final a in detail.ayahs)
        if ((a.translationFor(language) ?? '').isNotEmpty)
          a.translationFor(language)!,
    ];
    if (translations.isNotEmpty) {
      buffer
        ..write('\n\n')
        ..write(translations.join('\n'));
    }
    final translationName = language == 'ur'
        ? 'Fateh Muhammad Jalandhry'
        : 'Saheeh International';
    buffer
      ..write('\n\n— Quran ${entry.reference} (${detail.surahDisplayName})')
      ..write(
        '\nTanzil Uthmani (CC-BY 3.0) · $translationName via Quran & Sunnah Companion',
      );
    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: 'Dua · Quran ${entry.reference}',
      ),
    );
  }
}
