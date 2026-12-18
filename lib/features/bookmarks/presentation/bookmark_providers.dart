import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/bookmark_repository.dart';

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.watch(databaseProvider)),
);

final bookmarkedAyahIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchBookmarkedAyahIds(),
);

final ayahBookmarksProvider = StreamProvider<List<AyahBookmarkEntry>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchAyahBookmarks(),
);

final ayahBookmarkCountProvider = StreamProvider<int>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchAyahBookmarkCount(),
);

final ayahNotesProvider = StreamProvider<Map<int, String>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchAyahNotes(),
);

final ayahNoteEntriesProvider = StreamProvider<List<AyahNoteEntry>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchAyahNoteEntries(),
);

final bookmarkedHadithIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchBookmarkedHadithIds(),
);

final hadithBookmarksProvider = StreamProvider<List<HadithBookmarkEntry>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchHadithBookmarks(),
);

final bookmarkedHadeethEncIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(bookmarkRepositoryProvider).watchBookmarkedHadeethEncIds(),
);

final hadeethEncBookmarksProvider =
    StreamProvider<List<HadeethEncBookmarkEntry>>(
      (ref) => ref.watch(bookmarkRepositoryProvider).watchHadeethEncBookmarks(),
    );
