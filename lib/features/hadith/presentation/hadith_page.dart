import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import 'hadith_providers.dart';

/// Hadith collections list (Milestone 4: Arabic texts from
/// Open-Hadith-Data under ODbL; translations pending a lawful source).
class HadithPage extends ConsumerWidget {
  const HadithPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final async = ref.watch(hadithCollectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navHadith),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.search,
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: l10n.dataLoadError,
          message: '$e',
        ),
        data: (collections) {
          if (collections.isEmpty) {
            return EmptyState(
              icon: Icons.library_books_outlined,
              title: l10n.awaitingVerificationTitle,
              message: l10n.hadithDatasetPendingBody,
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              for (final collection in collections) ...[
                SectionCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.library_books_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      collection.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      [
                        if (collection.originalName != null)
                          collection.originalName!,
                        l10n.narrationsCountLabel(collection.narrationCount),
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        context.push('/hadith/collection/${collection.id}'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const SizedBox(height: AppSpacing.sm),
              SectionCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.favorite_border,
                    color: theme.colorScheme.secondary,
                  ),
                  title: Text(
                    l10n.selectedHadithsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: const Text('HadeethEnc.com · EN/UR'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/hadith/selected'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.hadithTranslationPendingNotice,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
