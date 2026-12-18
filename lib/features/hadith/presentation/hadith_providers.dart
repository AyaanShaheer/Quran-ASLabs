import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../data/hadeethenc_repository.dart';
import '../domain/hadeethenc_entry.dart';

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
