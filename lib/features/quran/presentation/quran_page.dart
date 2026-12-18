import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../reading_progress/presentation/journey_card.dart';
import 'quran_providers.dart';

/// Quran section: surah list (searchable) and juz navigation, both driven
/// by the local verified dataset.
class QuranPage extends ConsumerStatefulWidget {
  const QuranPage({super.key});

  @override
  ConsumerState<QuranPage> createState() => _QuranPageState();
}

class _QuranPageState extends ConsumerState<QuranPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navQuran),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: l10n.search,
              onPressed: () => context.push('/search'),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.surahsTab),
              Tab(text: l10n.juzTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SurahList(
              query: _query,
              onQueryChanged: (value) => setState(() => _query = value),
            ),
            const _JuzList(),
          ],
        ),
      ),
    );
  }
}

class _SurahList extends ConsumerWidget {
  const _SurahList({required this.query, required this.onQueryChanged});

  final String query;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(surahsProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: l10n.dataLoadError,
        message: '$e',
      ),
      data: (surahs) {
        final q = query.trim().toLowerCase();
        final filtered = q.isEmpty
            ? surahs
            : surahs.where((s) {
                return s.number.toString() == q ||
                    s.nameArabic.contains(query.trim()) ||
                    (s.transliteration?.toLowerCase().contains(q) ?? false) ||
                    (s.nameEnglish?.toLowerCase().contains(q) ?? false);
              }).toList();
        final showJourney = query.trim().isEmpty;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: l10n.searchSurahsHint,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: AppRadii.cardBorderRadius,
                  ),
                ),
                onChanged: onQueryChanged,
              ),
            ),
            Expanded(
              child: surahs.isEmpty
                  ? EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: l10n.awaitingVerificationTitle,
                      message: l10n.quranDatasetPendingBody,
                    )
                  : filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off,
                      title: l10n.search,
                      message: l10n.noSurahsMatch,
                    )
                  : ListView.builder(
                      // Journey card is the first list item (scrolls away,
                      // never squeezes the tab at large text scales).
                      itemCount: filtered.length + (showJourney ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (showJourney && index == 0) {
                          return const Padding(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.md,
                              AppSpacing.lg,
                              AppSpacing.md,
                            ),
                            child: JourneyCard(),
                          );
                        }
                        final surah = filtered[showJourney ? index - 1 : index];
                        return ListTile(
                          leading: CircleAvatar(child: Text('${surah.number}')),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  surah.displayName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  surah.nameArabic,
                                  style: const TextStyle(fontSize: 17),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            [
                              if (surah.nameEnglish != null &&
                                  surah.nameEnglish != surah.displayName)
                                surah.nameEnglish!,
                              l10n.ayahCountLabel(surah.ayahCount),
                              if (surah.revelationType != null)
                                surah.revelationType!,
                            ].join(' · '),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () =>
                              context.push('/quran/surah/${surah.number}'),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _JuzList extends ConsumerWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(juzListProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: l10n.dataLoadError,
        message: '$e',
      ),
      data: (juzs) {
        if (juzs.isEmpty) {
          return EmptyState(
            icon: Icons.menu_book_outlined,
            title: l10n.awaitingVerificationTitle,
            message: l10n.quranDatasetPendingBody,
          );
        }
        return ListView.builder(
          itemCount: juzs.length,
          itemBuilder: (context, index) {
            final juz = juzs[index];
            return ListTile(
              leading: CircleAvatar(child: Text('${juz.juz}')),
              title: Text(l10n.juzLabel(juz.juz)),
              subtitle: Text(l10n.startsAt(juz.startReference)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/quran/juz/${juz.juz}'),
            );
          },
        );
      },
    );
  }
}
