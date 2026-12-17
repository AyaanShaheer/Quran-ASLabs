import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/hadith_repository.dart';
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
