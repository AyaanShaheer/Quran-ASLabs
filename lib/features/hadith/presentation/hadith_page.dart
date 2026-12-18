import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/section_card.dart';

/// Hadith section hub (Milestone 9): the Bukhari/Muslim Arabic collections
/// were removed by product decision (they ship again only with a licensed
/// translation source). What remains: Selected Hadiths (HadeethEnc,
/// EN/UR, credited) and Quranic Duas grouped by topic with references.
class HadithPage extends StatelessWidget {
  const HadithPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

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
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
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
          SectionCard(
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.volunteer_activism_outlined,
                color: theme.colorScheme.secondary,
              ),
              title: Text(
                l10n.duasTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(l10n.duasSubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/hadith/duas'),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.duasSourceNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
            ),
          ),
        ],
      ),
    );
  }
}
