import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/quran_models.dart';

/// Read access to the locally seeded Quran dataset. All queries run against
/// the on-device Drift database — fully offline.
class QuranRepository {
  QuranRepository(this._db);

  final AppDatabase _db;

  Stream<List<SurahSummary>> watchSurahs() {
    final query = _db.select(_db.surahs)
      ..orderBy([(t) => OrderingTerm.asc(t.number)]);
    return query.watch().map((rows) => rows.map(_toSummary).toList());
  }

  Future<List<SurahSummary>> getSurahs() async {
    final query = _db.select(_db.surahs)
      ..orderBy([(t) => OrderingTerm.asc(t.number)]);
    return (await query.get()).map(_toSummary).toList();
  }

  Future<SurahSummary?> surahByNumber(int number) async {
    final row = await (_db.select(
      _db.surahs,
    )..where((t) => t.number.equals(number))).getSingleOrNull();
    return row == null ? null : _toSummary(row);
  }

  Future<SurahDetail?> getSurahDetail(int surahNumber) async {
    final surah = await surahByNumber(surahNumber);
    if (surah == null) return null;
    return SurahDetail(surah: surah, ayahs: await _loadAyahs(surah));
  }

  /// Detail for the surah containing the start of [juz], plus the ayah at
  /// which the juz begins (the reader scrolls there).
  Future<({SurahDetail detail, int startAyah})?> getJuzDetail(int juz) async {
    final ayah =
        await (_db.select(_db.ayahs)
              ..where((t) => t.juzNumber.equals(juz))
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .getSingleOrNull();
    if (ayah == null) return null;
    final surahRow = await (_db.select(
      _db.surahs,
    )..where((t) => t.id.equals(ayah.surahId))).getSingle();
    final detail = await getSurahDetail(surahRow.number);
    if (detail == null) return null;
    return (detail: detail, startAyah: ayah.ayahNumber);
  }

  Future<List<JuzSummary>> getJuzSummaries() async {
    final rows =
        await (_db.select(_db.ayahs)
              ..where((t) => t.juzNumber.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final surahNumberById = {
      for (final s in await _db.select(_db.surahs).get()) s.id: s.number,
    };
    final firstByJuz = <int, JuzSummary>{};
    for (final row in rows) {
      final juz = row.juzNumber!;
      firstByJuz.putIfAbsent(
        juz,
        () => JuzSummary(
          juz: juz,
          startSurahNumber: surahNumberById[row.surahId]!,
          startAyahNumber: row.ayahNumber,
        ),
      );
    }
    return firstByJuz.values.toList()..sort((a, b) => a.juz.compareTo(b.juz));
  }

  Future<AyahEntry?> ayahAt(int surahNumber, int ayahNumber) async {
    final surah = await (_db.select(
      _db.surahs,
    )..where((t) => t.number.equals(surahNumber))).getSingleOrNull();
    if (surah == null) return null;
    final ayahs = await _loadAyahs(_toSummary(surah));
    for (final ayah in ayahs) {
      if (ayah.ayahNumber == ayahNumber) return ayah;
    }
    return null;
  }

  Future<int?> ayahIdFor(int surahNumber, int ayahNumber) async {
    final surah = await (_db.select(
      _db.surahs,
    )..where((t) => t.number.equals(surahNumber))).getSingleOrNull();
    if (surah == null) return null;
    final row =
        await (_db.select(_db.ayahs)..where(
              (t) =>
                  t.surahId.equals(surah.id) & t.ayahNumber.equals(ayahNumber),
            ))
            .getSingleOrNull();
    return row?.id;
  }

  Future<List<AyahEntry>> _loadAyahs(SurahSummary surah) async {
    final rows =
        await (_db.select(_db.ayahs)
              ..where((t) => t.surahId.equals(surah.id))
              ..orderBy([(t) => OrderingTerm.asc(t.ayahNumber)]))
            .get();
    if (rows.isEmpty) return const [];
    final translations = await (_db.select(
      _db.translations,
    )..where((t) => t.ayahId.isIn(rows.map((r) => r.id).toList()))).get();
    final byAyah = <int, Map<String, String>>{};
    final translators = <int, Map<String, String>>{};
    for (final tr in translations) {
      byAyah.putIfAbsent(tr.ayahId, () => {})[tr.languageCode] =
          tr.translationText;
      translators.putIfAbsent(tr.ayahId, () => {})[tr.languageCode] =
          tr.translator;
    }
    return [
      for (final row in rows)
        AyahEntry(
          id: row.id,
          surahNumber: surah.number,
          ayahNumber: row.ayahNumber,
          arabicText: row.arabicText,
          juzNumber: row.juzNumber,
          translationsByLanguage: byAyah[row.id] ?? const {},
          translatorsByLanguage: translators[row.id] ?? const {},
        ),
    ];
  }

  SurahSummary _toSummary(Surah row) => SurahSummary(
    id: row.id,
    number: row.number,
    nameArabic: row.nameArabic,
    nameEnglish: row.nameEnglish,
    transliteration: row.transliteration,
    revelationType: row.revelationType,
    ayahCount: row.ayahCount,
    bismillahText: row.bismillahText,
  );
}
