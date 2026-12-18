import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../bookmarks/presentation/bookmark_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import '../domain/hadeethenc_entry.dart';
import 'hadith_providers.dart';

/// HadeethEnc selected-narration detail. All texts are shown verbatim;
/// the source credit + version line is part of the screen (their terms).
class HadeethEncDetailPage extends ConsumerWidget {
  const HadeethEncDetailPage({super.key, required this.hadeethEncId});

  final int hadeethEncId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final language = settings.localeCode;
    final async = ref.watch(hadeethEncEntryProvider(hadeethEncId));
    final bookmarkedIds =
        ref.watch(bookmarkedHadeethEncIdsProvider).value ?? const <int>{};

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
      data: (entry) {
        if (entry == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.library_books_outlined,
              title: l10n.awaitingVerificationTitle,
              message: l10n.hadithDatasetPendingBody,
            ),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.selectedHadithsTitle),
            actions: [
              if (entry.rowId != null)
                IconButton(
                  icon: Icon(
                    bookmarkedIds.contains(entry.rowId)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: bookmarkedIds.contains(entry.rowId)
                        ? theme.colorScheme.secondary
                        : null,
                  ),
                  tooltip: l10n.bookmarkHadith,
                  onPressed: () => ref
                      .read(bookmarkRepositoryProvider)
                      .toggleHadeethEncBookmark(entry.rowId!),
                ),
              IconButton(
                icon: const Icon(Icons.share_outlined),
                tooltip: l10n.shareHadith,
                onPressed: () => _share(entry, language),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Chip(label: Text('HadeethEnc ${entry.hadeethEncId}')),
              const SizedBox(height: AppSpacing.md),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  entry.matnAr,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: settings.arabicFontSize,
                    height: 1.9,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              _BodySection(
                title: l10n.translation,
                body: entry.matnFor(language),
                isRtl: language == 'ur',
                fontSize: settings.translationFontSize,
              ),
              _BodySection(
                title: l10n.explanationLabel,
                body: entry.explanationFor(language),
                isRtl: language == 'ur',
                fontSize: settings.translationFontSize,
              ),
              _BodySection(
                title: l10n.benefitsLabel,
                body: entry.benefitsFor(language),
                isRtl: language == 'ur',
                fontSize: settings.translationFontSize,
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _MetaRow(l10n.gradeLabel, entry.gradeFor(language)),
                    _MetaRow(l10n.referenceLabel, entry.takhrijFor(language)),
                    const Divider(),
                    Text(
                      'HadeethEnc.com',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Source: https://hadeethenc.com',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.66,
                        ),
                      ),
                    ),
                    if (entry.link != null)
                      TextButton(
                        onPressed: () => _open(entry.link!),
                        child: Text(l10n.openSource),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        );
      },
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _share(HadeethEncEntry entry, String language) async {
    final buffer = StringBuffer(entry.matnAr);
    final translation = entry.matnFor(language);
    if (translation != null && translation.isNotEmpty) {
      buffer
        ..write('\n\n')
        ..write(translation);
    }
    buffer
      ..write('\n\n— HadeethEnc ${entry.hadeethEncId}')
      ..write('\nSource: HadeethEnc.com (https://hadeethenc.com)');
    await SharePlus.instance.share(
      ShareParams(
        text: buffer.toString(),
        subject: 'HadeethEnc ${entry.hadeethEncId}',
      ),
    );
  }
}

class _BodySection extends StatelessWidget {
  const _BodySection({
    required this.title,
    required this.body,
    required this.isRtl,
    required this.fontSize,
  });

  final String title;
  final String? body;
  final bool isRtl;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (body == null || body!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Directionality(
            textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Text(
              body!,
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
              style: TextStyle(fontSize: fontSize, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.label, this.value);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
              ),
            ),
          ),
          Expanded(child: Text(value!)),
        ],
      ),
    );
  }
}
