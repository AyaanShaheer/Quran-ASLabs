import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../quran/domain/quran_models.dart';
import '../../quran/presentation/quran_providers.dart';
import '../domain/dua_entry.dart';

/// A dua entry resolved to its verbatim Quran verses.
class DuaDetail {
  const DuaDetail({
    required this.entry,
    required this.ayahs,
    required this.surahDisplayName,
  });

  final DuaEntry entry;
  final List<AyahEntry> ayahs;
  final String surahDisplayName;
}

/// Loads the entry's verses from the licensed Quran dataset (no dua text
/// is stored in this feature — everything renders from the Quran tables).
final duaDetailProvider = FutureProvider.family<DuaDetail?, int>((
  ref,
  id,
) async {
  final entry = duaById(id);
  if (entry == null) return null;
  final repo = ref.watch(quranRepositoryProvider);
  final surah = await repo.surahByNumber(entry.surahNumber);
  final ayahs = <AyahEntry>[];
  for (var a = entry.ayahStart; a <= entry.ayahTo; a++) {
    final ayah = await repo.ayahAt(entry.surahNumber, a);
    if (ayah == null) return null;
    ayahs.add(ayah);
  }
  return DuaDetail(
    entry: entry,
    ayahs: ayahs,
    surahDisplayName: surah?.displayName ?? '${entry.surahNumber}',
  );
});
