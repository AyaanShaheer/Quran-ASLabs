import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/app_localizations.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/empty_state.dart';
import '../../duas/domain/dua_entry.dart';
import '../../duas/presentation/dua_labels.dart';
import '../../reading_progress/presentation/reading_progress_providers.dart';
import 'bookmark_providers.dart';

/// Saved section: Quran bookmarks (real), Hadith bookmarks (Milestone 4),
/// reading history (real), and personal notes (real). All offline.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navSaved),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.savedQuranTab),
              Tab(text: l10n.savedHadithTab),
              Tab(text: l10n.historyTab),
              Tab(text: l10n.notesTab),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            const _QuranBookmarksTab(),
            const _HadithBookmarksTab(),
            const _HistoryTab(),
            const _NotesTab(),
          ],
        ),
      ),
    );
  }
}

class _QuranBookmarksTab extends ConsumerWidget {
  const _QuranBookmarksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(ayahBookmarksProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: l10n.dataLoadError,
        message: '$e',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyState(
            icon: Icons.bookmark_outline,
            title: l10n.bookmarks,
            message: l10n.noBookmarksYet,
          );
        }
        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: const Icon(Icons.bookmark),
              title: Text(
                '${entry.surahNameArabic} · ${entry.reference}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  entry.arabicText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.remove,
                onPressed: () => ref
                    .read(bookmarkRepositoryProvider)
                    .removeBookmark(entry.bookmarkId),
              ),
              onTap: () => context.push(
                '/quran/surah/${entry.surahNumber}?ayah=${entry.ayahNumber}',
              ),
            );
          },
        );
      },
    );
  }
}

class _HadithBookmarksTab extends ConsumerWidget {
  const _HadithBookmarksTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(hadeethEncBookmarksProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            'Selected Hadiths (HadeethEnc)',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: async.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => EmptyState(
              icon: Icons.error_outline,
              title: l10n.dataLoadError,
              message: '$e',
            ),
            data: (entries) {
              if (entries.isEmpty) {
                return EmptyState(
                  icon: Icons.bookmark_outline,
                  title: l10n.bookmarks,
                  message: l10n.noBookmarksYet,
                );
              }
              return ListView.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return ListTile(
                    leading: const Icon(Icons.favorite),
                    title: Text(
                      entry.titleAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        entry.arabicText,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: l10n.remove,
                      onPressed: () => ref
                          .read(bookmarkRepositoryProvider)
                          .removeBookmark(entry.bookmarkId),
                    ),
                    onTap: () =>
                        context.push('/hadith/selected/${entry.hadeethEncId}'),
                  );
                },
              );
            },
          ),
        ),
        const _DuaBookmarksSection(),
      ],
    );
  }
}

class _DuaBookmarksSection extends ConsumerWidget {
  const _DuaBookmarksSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final ids = ref.watch(duaBookmarksProvider).value ?? const <int>[];
    final entries = [
      for (final id in ids)
        if (duaById(id) != null) duaById(id)!,
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            l10n.duasTitle,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        for (final entry in entries)
          ListTile(
            leading: Icon(duaCategoryIcon(entry.category)),
            title: Text(
              '${entry.reference} · ${duaCategoryLabel(l10n, entry.category)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.remove,
              onPressed: () => ref
                  .read(bookmarkRepositoryProvider)
                  .toggleDuaBookmark(entry.id),
            ),
            onTap: () => context.push('/hadith/duas/${entry.id}'),
          ),
      ],
    );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(recentProgressProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: l10n.dataLoadError,
        message: '$e',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyState(
            icon: Icons.history,
            title: l10n.historyTab,
            message: l10n.noHistoryYet,
          );
        }
        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: Icon(
                entry.explicitlyMarkedRead
                    ? Icons.check_circle
                    : Icons.menu_book_outlined,
              ),
              title: Text(
                '${entry.surahNameArabic} · ${entry.reference}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                entry.lastReadAt.toLocal().toString().split('.').first,
              ),
              onTap: () => context.push(
                '/quran/surah/${entry.surahNumber}?ayah=${entry.ayahNumber}',
              ),
            );
          },
        );
      },
    );
  }
}

class _NotesTab extends ConsumerWidget {
  const _NotesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(ayahNoteEntriesProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => EmptyState(
        icon: Icons.error_outline,
        title: l10n.dataLoadError,
        message: '$e',
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return EmptyState(
            icon: Icons.sticky_note_2_outlined,
            title: l10n.notesTab,
            message: l10n.noNotesYet,
          );
        }
        return ListView.builder(
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(entry.note, maxLines: 3),
              subtitle: Text('${entry.surahNameArabic} · ${entry.reference}'),
              onTap: () => context.push(
                '/quran/surah/${entry.surahNumber}?ayah=${entry.ayahNumber}',
              ),
            );
          },
        );
      },
    );
  }
}
