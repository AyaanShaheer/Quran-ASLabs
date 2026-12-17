import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/quran_repository.dart';
import '../domain/quran_models.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => QuranRepository(ref.watch(databaseProvider)),
);

final surahsProvider = StreamProvider<List<SurahSummary>>(
  (ref) => ref.watch(quranRepositoryProvider).watchSurahs(),
);

final surahDetailProvider = FutureProvider.family<SurahDetail?, int>(
  (ref, surahNumber) =>
      ref.watch(quranRepositoryProvider).getSurahDetail(surahNumber),
);

final juzDetailProvider =
    FutureProvider.family<({SurahDetail detail, int startAyah})?, int>(
      (ref, juz) => ref.watch(quranRepositoryProvider).getJuzDetail(juz),
    );

final juzListProvider = FutureProvider<List<JuzSummary>>(
  (ref) => ref.watch(quranRepositoryProvider).getJuzSummaries(),
);
