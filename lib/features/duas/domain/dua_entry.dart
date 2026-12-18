/// A Quranic supplication entry: a verse range from the licensed Quran
/// dataset, grouped under a topic. No religious text is authored here —
/// Arabic and translations are loaded verbatim from the app's existing
/// Tanzil/Saheeh International/Jalandhry data at runtime; this list only
/// selects verse ranges and groups them by topic. References are exact
/// (surah:ayah) and covered by test/duas_test.dart against the dataset.
enum DuaCategory {
  marriage,
  success,
  sleep,
  forgiveness,
  provision,
  peace,
  guidance,
  parents,
}

class DuaEntry {
  const DuaEntry({
    required this.id,
    required this.category,
    required this.surahNumber,
    required this.ayahStart,
    this.ayahEnd,
  });

  /// Stable id (also the bookmarks content id — never renumber).
  final int id;
  final DuaCategory category;
  final int surahNumber;
  final int ayahStart;
  final int? ayahEnd;

  int get ayahTo => ayahEnd ?? ayahStart;

  String get reference => ayahEnd == null || ayahEnd == ayahStart
      ? '$surahNumber:$ayahStart'
      : '$surahNumber:$ayahStart-$ayahEnd';

  bool containsAyah(int surah, int ayah) =>
      surah == surahNumber && ayah >= ayahStart && ayah <= ayahTo;
}

/// Curated Quranic supplications by topic. Verse ranges verified against
/// `assets/data/quran-tanzil-1.1/quran.json` ayah counts.
const List<DuaEntry> duaEntries = [
  // Marriage & Family
  DuaEntry(
    id: 1,
    category: DuaCategory.marriage,
    surahNumber: 25,
    ayahStart: 74,
  ),
  DuaEntry(
    id: 2,
    category: DuaCategory.marriage,
    surahNumber: 3,
    ayahStart: 38,
  ),
  DuaEntry(
    id: 3,
    category: DuaCategory.marriage,
    surahNumber: 37,
    ayahStart: 100,
  ),
  // Success & Ease
  DuaEntry(
    id: 4,
    category: DuaCategory.success,
    surahNumber: 2,
    ayahStart: 201,
  ),
  DuaEntry(
    id: 5,
    category: DuaCategory.success,
    surahNumber: 20,
    ayahStart: 25,
    ayahEnd: 28,
  ),
  DuaEntry(
    id: 6,
    category: DuaCategory.success,
    surahNumber: 14,
    ayahStart: 40,
  ),
  // Sleep & Night
  DuaEntry(id: 7, category: DuaCategory.sleep, surahNumber: 39, ayahStart: 42),
  DuaEntry(id: 8, category: DuaCategory.sleep, surahNumber: 2, ayahStart: 255),
  DuaEntry(
    id: 9,
    category: DuaCategory.sleep,
    surahNumber: 114,
    ayahStart: 1,
    ayahEnd: 6,
  ),
  DuaEntry(
    id: 10,
    category: DuaCategory.sleep,
    surahNumber: 113,
    ayahStart: 1,
    ayahEnd: 5,
  ),
  // Forgiveness
  DuaEntry(
    id: 11,
    category: DuaCategory.forgiveness,
    surahNumber: 2,
    ayahStart: 286,
  ),
  DuaEntry(
    id: 12,
    category: DuaCategory.forgiveness,
    surahNumber: 3,
    ayahStart: 147,
  ),
  DuaEntry(
    id: 13,
    category: DuaCategory.forgiveness,
    surahNumber: 40,
    ayahStart: 7,
  ),
  DuaEntry(
    id: 14,
    category: DuaCategory.forgiveness,
    surahNumber: 59,
    ayahStart: 10,
  ),
  // Provision & Sustenance
  DuaEntry(
    id: 15,
    category: DuaCategory.provision,
    surahNumber: 5,
    ayahStart: 114,
  ),
  DuaEntry(
    id: 16,
    category: DuaCategory.provision,
    surahNumber: 28,
    ayahStart: 24,
  ),
  DuaEntry(
    id: 17,
    category: DuaCategory.provision,
    surahNumber: 3,
    ayahStart: 26,
    ayahEnd: 27,
  ),
  // Peace & Relief
  DuaEntry(id: 18, category: DuaCategory.peace, surahNumber: 13, ayahStart: 28),
  DuaEntry(
    id: 19,
    category: DuaCategory.peace,
    surahNumber: 94,
    ayahStart: 5,
    ayahEnd: 6,
  ),
  DuaEntry(id: 20, category: DuaCategory.peace, surahNumber: 2, ayahStart: 152),
  // Guidance
  DuaEntry(
    id: 21,
    category: DuaCategory.guidance,
    surahNumber: 1,
    ayahStart: 6,
  ),
  DuaEntry(
    id: 22,
    category: DuaCategory.guidance,
    surahNumber: 18,
    ayahStart: 10,
  ),
  DuaEntry(
    id: 23,
    category: DuaCategory.guidance,
    surahNumber: 20,
    ayahStart: 114,
  ),
  // For Parents
  DuaEntry(
    id: 24,
    category: DuaCategory.parents,
    surahNumber: 17,
    ayahStart: 24,
  ),
  DuaEntry(
    id: 25,
    category: DuaCategory.parents,
    surahNumber: 46,
    ayahStart: 15,
  ),
  DuaEntry(
    id: 26,
    category: DuaCategory.parents,
    surahNumber: 71,
    ayahStart: 28,
  ),
];

DuaEntry? duaById(int id) {
  for (final e in duaEntries) {
    if (e.id == id) return e;
  }
  return null;
}
