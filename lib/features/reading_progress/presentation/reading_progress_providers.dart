import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/reading_progress_repository.dart';

final readingProgressRepositoryProvider = Provider<ReadingProgressRepository>(
  (ref) => ReadingProgressRepository(ref.watch(databaseProvider)),
);

final markedReadCountProvider = StreamProvider<int>(
  (ref) => ref.watch(readingProgressRepositoryProvider).watchMarkedReadCount(),
);

final markedReadTodayCountProvider = StreamProvider<int>(
  (ref) =>
      ref.watch(readingProgressRepositoryProvider).watchMarkedReadTodayCount(),
);

final lastOpenedProvider = StreamProvider<ProgressEntry?>(
  (ref) => ref.watch(readingProgressRepositoryProvider).watchLastOpened(),
);

final recentProgressProvider = StreamProvider<List<ProgressEntry>>(
  (ref) => ref.watch(readingProgressRepositoryProvider).watchRecent(8),
);

final markedAyahNumbersProvider = StreamProvider.family<Set<int>, int>(
  (ref, surahNumber) => ref
      .watch(readingProgressRepositoryProvider)
      .watchMarkedAyahNumbers(surahNumber),
);
