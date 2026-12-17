// Search tests: FTS5 path (when the platform SQLite supports it) and the
// LIKE fallback must return the same references for fixture data.
// All seeded text is synthetic (see fixtures.dart).

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/features/search/data/search_repository.dart';

import 'fixtures.dart';

Future<AppDatabase> seededDb() async {
  final db = AppDatabase.memory();
  await db
      .into(db.licenses)
      .insert(
        LicensesCompanion.insert(
          name: 'Fixture Licence v1',
          termsSummary: 'fixture terms',
          redistributionOk: const Value(true),
        ),
      );
  final importer = DatasetImporter(db);
  await importer.importQuran(fixtureManifest(), validQuranFixture());
  await importer.importHadith(
    fixtureManifest(
      recordCounts: const {},
      sourceName: 'Fixture Hadith Source (synthetic)',
      datasetVersion: 'fixture-hadith-1',
    ),
    validHadithFixture(),
  );
  return db;
}

void main() {
  test('fallback LIKE search finds ayah and hadith references', () async {
    final db = await seededDb();
    addTearDown(db.close);
    final repo = SearchRepository(db, fts5AvailableOverride: false);

    expect(await repo.isFts5Available(), isFalse);
    expect(await repo.rebuildIndex(), isFalse);

    final bright = await repo.search('bright');
    final ayahRefs = bright
        .where((h) => h.kind == 'ayah')
        .map((h) => h.reference);
    expect(ayahRefs, containsAll(['1:3', '2:2']));
    // Display text comes from source tables, unmodified.
    final hit = bright.firstWhere((h) => h.reference == '1:3');
    expect(hit.translationText, contains('bright morning'));

    final fixtureHits = await repo.search('fixture narration', kind: 'hadith');
    expect(fixtureHits.map((h) => h.reference), containsAll(['1', '2']));

    // Arabic-side (source text) matching also works.
    final arabicSide = await repo.search('alpha');
    expect(arabicSide.map((h) => h.reference), contains('1:1'));
  });

  test(
    'FTS5 search matches fallback references (skipped if unsupported)',
    () async {
      final db = await seededDb();
      addTearDown(db.close);
      final repo = SearchRepository(db);

      final available = await repo.isFts5Available();
      if (!available) {
        markTestSkipped('FTS5 not available in this SQLite build');
        return;
      }
      expect(await repo.rebuildIndex(), isTrue);

      final bright = await repo.search('bright');
      expect(
        bright.where((h) => h.kind == 'ayah').map((h) => h.reference),
        containsAll(['1:3', '2:2']),
      );

      final phrase = await repo.search('bright morning');
      expect(phrase.map((h) => h.reference), contains('1:3'));

      // Empty / nonsense queries return nothing rather than throwing.
      expect(await repo.search('   '), isEmpty);
      expect(await repo.search('zzzznomatch'), isEmpty);
    },
  );

  test('index rebuild reflects source-table immutability', () async {
    final db = await seededDb();
    addTearDown(db.close);
    final repo = SearchRepository(db);
    final available = await repo.isFts5Available();
    if (!available) {
      markTestSkipped('FTS5 not available in this SQLite build');
      return;
    }
    await repo.rebuildIndex();
    await repo.search('bright');
    // Source text is byte-identical after indexing/searching.
    final ayah = await (db.select(
      db.ayahs,
    )..where((t) => t.ayahNumber.equals(3))).getSingle();
    expect(ayah.arabicText, 'fixture alpha three');
  });
}
