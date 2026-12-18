import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_card.dart';
import '../../audio/domain/audio_state.dart';
import '../../audio/presentation/audio_providers.dart';
import '../../hadith/presentation/hadith_of_day_card.dart';
import '../../prayer/presentation/prayer_times_card.dart';
import '../../prayer/presentation/qibla_card.dart';
import '../../quran/presentation/quran_providers.dart';
import '../../reading_progress/data/reading_progress_repository.dart';
import '../../reading_progress/presentation/reading_progress_providers.dart';

/// Premium dashboard (Milestone 8 layout, per product feedback):
/// greeting → Hadith of the Day → Prayer Times → Qibla → Continue
/// Reading → quick actions → recent activity. Every statistic is
/// derived from local records; "My Quran Journey" lives in the Quran
/// section now. Featured-content cards remain deferred until records
/// approved for featuring exist.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final shell = StatefulNavigationShell.of(context);

    final lastOpened = ref.watch(lastOpenedProvider).value;
    final recent = ref.watch(recentProgressProvider).value ?? const [];
    final audioState =
        ref.watch(audioStateProvider).value ?? const AudioUiState();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navHome)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            l10n.greeting,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.welcomeSubtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const HadithOfDayCard(),
          const SizedBox(height: AppSpacing.lg),
          const PrayerTimesCard(),
          const SizedBox(height: AppSpacing.lg),
          const QiblaCard(),
          const SizedBox(height: AppSpacing.lg),

          // Continue reading — exact saved position from progress records.
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: l10n.continueReading),
                if (lastOpened == null)
                  EmptyState(
                    icon: Icons.menu_book_outlined,
                    title: l10n.noReadingYetTitle,
                    message: l10n.noReadingYetBody,
                    actionLabel: l10n.readQuran,
                    onAction: () => shell.goBranch(1),
                  )
                else
                  _ContinueReadingBody(entry: lastOpened),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          SectionHeader(title: l10n.quickActions),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.menu_book_outlined,
                  label: l10n.readQuran,
                  onTap: () => shell.goBranch(1),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _QuickAction(
                  icon: Icons.library_books_outlined,
                  label: l10n.browseHadith,
                  onTap: () => shell.goBranch(2),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _QuickAction(
                  icon: Icons.bookmark_outline,
                  label: l10n.bookmarks,
                  onTap: () => shell.goBranch(3),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _QuickAction(
                  icon: Icons.search,
                  label: l10n.search,
                  onTap: () => context.push('/search'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _QuickAction(
            icon: Icons.headphones_outlined,
            label: l10n.continueListening,
            subtitle: audioState.hasTrack
                ? '${l10n.surahTitle(audioState.surahNumber ?? 0)} \u00b7 '
                      '${audioState.surahNumber}:${audioState.ayahNumber}'
                : l10n.continueListeningEmpty,
            onTap: audioState.hasTrack
                ? () => context.push(
                    '/quran/surah/${audioState.surahNumber}'
                    '?ayah=${audioState.ayahNumber}',
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.lg),

          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(title: l10n.recentActivity),
                if (recent.isEmpty)
                  Text(
                    l10n.noActivityYet,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.72,
                      ),
                    ),
                  )
                else
                  for (final entry in recent)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(
                        '${entry.surahNameArabic} \u00b7 ${entry.reference}',
                      ),
                      subtitle: Text(
                        entry.explicitlyMarkedRead
                            ? l10n.markedAsReadAction
                            : entry.lastReadAt
                                  .toLocal()
                                  .toString()
                                  .split('.')
                                  .first,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        '/quran/surah/${entry.surahNumber}?ayah=${entry.ayahNumber}',
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueReadingBody extends ConsumerWidget {
  const _ContinueReadingBody({required this.entry});

  final ProgressEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final surahAsync = ref.watch(surahDetailProvider(entry.surahNumber));
    final surah = surahAsync.value?.surah;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          surah == null
              ? '${l10n.surahTitle(entry.surahNumber)} · ${entry.reference}'
              : '${surah.displayName} (${surah.nameArabic}) · ${entry.reference}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          entry.explicitlyMarkedRead
              ? l10n.markedAsReadAction
              : l10n.resumeReading,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => context.push(
            '/quran/surah/${entry.surahNumber}?ayah=${entry.ayahNumber}',
          ),
          child: Text(l10n.resumeReading),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardBorderRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: onTap == null
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                    : theme.colorScheme.secondary,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: onTap == null
                      ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                      : null,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
