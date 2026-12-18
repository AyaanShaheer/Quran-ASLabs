import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../quran/presentation/quran_providers.dart';
import '../domain/dua_entry.dart';
import 'dua_labels.dart';

/// Duas grouped by topic (marriage, success, sleep, …). Every entry is a
/// Quran verse range shown verbatim with its reference on the detail page.
class DuasListPage extends ConsumerWidget {
  const DuasListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final nameByNumber = {for (final s in surahs) s.number: s.displayName};

    final children = <Widget>[];
    for (final category in DuaCategory.values) {
      final entries = duaEntries.where((e) => e.category == category).toList();
      if (entries.isEmpty) continue;
      children.add(
        Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.xl,
            bottom: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                duaCategoryIcon(category),
                size: 18,
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                duaCategoryLabel(l10n, category),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      );
      for (final entry in entries) {
        children.add(
          ListTile(
            leading: Chip(
              label: Text(entry.reference),
              visualDensity: VisualDensity.compact,
            ),
            title: Text(nameByNumber[entry.surahNumber] ?? ''),
            subtitle: Text(duaCategoryLabel(l10n, category)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/hadith/duas/${entry.id}'),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.duasTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: children,
      ),
    );
  }
}
