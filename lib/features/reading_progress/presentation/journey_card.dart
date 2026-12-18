import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';
import '../../bookmarks/presentation/bookmark_providers.dart';
import '../../settings/presentation/settings_providers.dart';
import 'reading_progress_providers.dart';

/// "My Quran Journey" — lives at the top of the Quran section (moved from
/// Home in Milestone 8 per product feedback). Counts come only from
/// explicit marks and bookmarks; the bar tracks today's explicit marks
/// against the daily goal.
class JourneyCard extends ConsumerWidget {
  const JourneyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final markedCount = ref.watch(markedReadCountProvider).value ?? 0;
    final markedToday = ref.watch(markedReadTodayCountProvider).value ?? 0;
    final savedCount = ref.watch(ayahBookmarkCountProvider).value ?? 0;
    final goal = settings.dailyGoalAyahs;

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: l10n.myJourney),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: '$markedCount',
                  label: l10n.markedAsRead,
                ),
              ),
              Expanded(
                child: _StatTile(
                  value: '$goal ${l10n.ayahs}',
                  label: l10n.dailyGoal,
                ),
              ),
              Expanded(
                child: _StatTile(value: '$savedCount', label: l10n.savedVerses),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.xs),
            child: LinearProgressIndicator(
              value: goal == 0 ? 0 : (markedToday / goal).clamp(0, 1),
              minHeight: 8,
              backgroundColor: theme.colorScheme.primary.withValues(
                alpha: 0.12,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$markedToday / $goal ${l10n.ayahsPerDay}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
          ),
        ),
      ],
    );
  }
}
