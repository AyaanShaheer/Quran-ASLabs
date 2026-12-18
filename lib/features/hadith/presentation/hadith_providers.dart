import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/hadeethenc_repository.dart';
import '../data/hadith_repository.dart';
import '../domain/hadeethenc_entry.dart';
import '../domain/hadith_models.dart';

final hadithRepositoryProvider = Provider<HadithRepository>(
  (ref) => HadithRepository(ref.watch(databaseProvider)),
);

final hadithCollectionsProvider = StreamProvider<List<HadithCollectionSummary>>(
  (ref) => ref.watch(hadithRepositoryProvider).watchCollections(),
);

final hadithCollectionProvider =
    FutureProvider.family<HadithCollectionSummary?, int>(
      (ref, id) => ref.watch(hadithRepositoryProvider).getCollection(id),
    );

final hadithNarrationDetailProvider =
    FutureProvider.family<HadithNarrationDetail?, int>(
      (ref, id) => ref.watch(hadithRepositoryProvider).getNarrationDetail(id),
    );

final hadeethEncRepositoryProvider = Provider<HadeethEncRepository>(
  (ref) => HadeethEncRepository(ref.watch(databaseProvider)),
);

final hadeethEncEntryProvider = FutureProvider.family<HadeethEncEntry?, int>(
  (ref, hadeethEncId) =>
      ref.watch(hadeethEncRepositoryProvider).byHadeethEncId(hadeethEncId),
);

/// Deterministic Hadith of the Day for the current local date.
final hadeethOfDayProvider = FutureProvider<HadeethEncEntry?>(
  (ref) => ref.watch(hadeethEncRepositoryProvider).dailyEntry(DateTime.now()),
);

final hadeethEncCountProvider = FutureProvider<int>(
  (ref) => ref.watch(hadeethEncRepositoryProvider).count(),
);
