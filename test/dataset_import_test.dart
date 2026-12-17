// Importer gate tests: verified-status gate, licence gate, transactional
// import of synthetic fixtures, re-import refusal. No real content.

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';

import 'fixtures.dart';

void main() {
  // Tests intentionally open isolated in-memory databases side by side.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late DatasetImporter importer;

  setUp(() async {
    db = AppDatabase.memory();
    importer = DatasetImporter(db);
    await db
        .into(db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: 'Fixture Licence v1',
            termsSummary: 'fixture terms',
            redistributionOk: const Value(true),
          ),
        );
  });
  tearDown(() async {
    await db.close();
  });

  test('imports a verified quran fixture transactionally', () async {
    final result = await importer.importQuran(
      fixtureManifest(),
      validQuranFixture(),
    );
    expect(result.recordCounts, {'surahs': 2, 'ayahs': 5, 'translations': 5});
    expect(await db.select(db.surahs).get(), hasLength(2));
    expect(await db.select(db.ayahs).get(), hasLength(5));
    expect(await db.select(db.translations).get(), hasLength(5));
    final source = await db.select(db.sources).getSingle();
    expect(source.name, 'Fixture Source (synthetic)');
    expect(source.datasetVersion, 'fixture-1');
  });

  test('refuses unverified manifests and inserts nothing', () async {
    await expectLater(
      importer.importQuran(
        fixtureManifest(status: 'pending'),
        validQuranFixture(),
      ),
      throwsA(isA<DatasetImportException>()),
    );
    expect(await db.select(db.surahs).get(), isEmpty);
    expect(await db.select(db.sources).get(), isEmpty);
  });

  test('refuses invalid datasets with all verifier issues attached', () async {
    final broken = validQuranFixture();
    final badData = QuranDatasetFile(
      surahs: broken.surahs,
      ayahs: [...broken.ayahs],
      translations: [
        ...broken.translations,
        ...broken.translations, // duplicates
      ],
    );
    await expectLater(
      importer.importQuran(fixtureManifest(recordCounts: const {}), badData),
      throwsA(
        isA<DatasetImportException>().having(
          (e) => e.issues.length,
          'issues',
          greaterThan(0),
        ),
      ),
    );
    expect(await db.select(db.ayahs).get(), isEmpty);
  });

  test('second import of the same source+version is refused', () async {
    await importer.importQuran(fixtureManifest(), validQuranFixture());
    await expectLater(
      importer.importQuran(fixtureManifest(), validQuranFixture()),
      throwsA(isA<DatasetImportException>()),
    );
    expect(await db.select(db.surahs).get(), hasLength(2));
  });

  test(
    'hadith import preserves references and keeps missing grading missing',
    () async {
      final manifest = fixtureManifest(
        recordCounts: const {},
        scope: 'partial',
      );
      final result = await importer.importHadith(
        manifest,
        validHadithFixture(),
      );
      expect(result.recordCounts['narrations'], 2);

      final narrations = await db.select(db.hadithNarrations).get();
      expect(narrations.map((n) => n.referenceNumber), containsAll(['1', '2']));
      expect(
        narrations.every((n) => n.numberingScheme == 'fixture-scheme'),
        isTrue,
      );

      final gradings = await db.select(db.hadithGradings).get();
      expect(gradings, hasLength(1)); // n2 has NO grading row — stays missing
      expect(gradings.single.scholar, 'Fixture Scholar');
    },
  );

  test('verified manifest with recorded terms registers the licence', () async {
    final db2 = AppDatabase.memory();
    addTearDown(db2.close);
    final importer2 = DatasetImporter(db2);
    final manifest = fixtureManifest(
      licenseTermsSummary: 'fixture terms recorded by a human reviewer',
      licenseRedistributionOk: true,
    );
    await importer2.importQuran(manifest, validQuranFixture());
    final licences = await db2.select(db2.licenses).get();
    expect(licences, hasLength(1));
    expect(licences.single.redistributionOk, isTrue);
    expect(await db2.select(db2.surahs).get(), hasLength(2));
  });

  test(
    'recorded terms without redistribution permission are refused',
    () async {
      final db2 = AppDatabase.memory();
      addTearDown(db2.close);
      final importer2 = DatasetImporter(db2);
      await expectLater(
        importer2.importQuran(
          fixtureManifest(licenseTermsSummary: 'fixture terms'),
          validQuranFixture(),
        ),
        throwsA(isA<DatasetImportException>()),
      );
      expect(await db2.select(db2.sources).get(), isEmpty);
    },
  );

  test('unregistered licence blocks import', () async {
    final db2 = AppDatabase.memory();
    addTearDown(db2.close);
    final importer2 = DatasetImporter(db2);
    await expectLater(
      importer2.importQuran(fixtureManifest(), validQuranFixture()),
      throwsA(isA<DatasetImportException>()),
    );
    expect(await db2.select(db2.sources).get(), isEmpty);
  });
}
