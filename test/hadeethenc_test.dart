// HadeethEnc repository/import tests: synthetic fixture entries for
// behaviour, plus the real bundled dataset integrity test (counts,
// checksum, import, daily-pick determinism).

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart'
    hide HadeethEncEntry;
import 'package:quran_sunnah_companion/features/hadith/data/hadeethenc_repository.dart';
import 'package:quran_sunnah_companion/features/hadith/domain/hadeethenc_entry.dart';

import 'fixtures.dart';

List<HadeethEncEntry> fixtureEntries() => const [
  HadeethEncEntry(
    hadeethEncId: 101,
    titleAr: 'FixtureTitleAlphaArabic',
    titleEn: 'Fixture title alpha',
    titleUr: 'Fixture title ur alpha',
    matnAr: 'fixture arabic narration alpha',
    matnEn: 'fixture english narration alpha',
    matnUr: 'fixture urdu narration alpha',
    explanationEn: 'fixture explanation alpha',
    gradeEn: '[Authentic]',
    takhrijEn: '[Agreed upon]',
    link: 'https://example.invalid/hadith/101',
  ),
  HadeethEncEntry(
    hadeethEncId: 102,
    titleAr: 'FixtureTitleBetaArabic',
    matnAr: 'fixture arabic narration beta',
    matnEn: 'fixture english narration beta',
  ),
];

DatasetManifest hadeethEncManifest() => fixtureManifest(
  recordCounts: const {},
  sourceName: 'Fixture HadeethEnc (synthetic)',
  datasetVersion: 'fixture-he-1',
  licenseTermsSummary: 'fixture terms recorded by a human reviewer',
  licenseRedistributionOk: true,
);

void main() {
  group('fixture import + repository', () {
    late AppDatabase db;
    late HadeethEncRepository repo;

    setUp(() async {
      db = AppDatabase.memory();
      await DatasetImporter(db)
          .importHadeethEnc(hadeethEncManifest(), fixtureEntries());
      repo = HadeethEncRepository(db);
    });
    tearDown(() async {
      await db.close();
    });

    test('imports entries and resolves by id', () async {
      expect(await repo.count(), 2);
      final entry = await repo.byHadeethEncId(101);
      expect(entry?.matnEn, contains('english narration alpha'));
      expect(entry?.matnFor('ur'), contains('urdu narration alpha'));
      expect(entry?.matnFor('en'), contains('english narration alpha'));
    });

    test('daily pick is deterministic per date and cycles', () async {
      final a = await repo.dailyEntry(DateTime(2026, 12, 18));
      final b = await repo.dailyEntry(DateTime(2026, 12, 18, 23, 59));
      final c = await repo.dailyEntry(DateTime(2026, 12, 19));
      expect(a?.hadeethEncId, b?.hadeethEncId);
      expect(a?.hadeethEncId, isNot(c?.hadeethEncId));
    });

    test('search matches english and arabic text', () async {
      final en = await repo.search('english narration beta');
      expect(en.single.hadeethEncId, 102);
      final ar = await repo.search('arabic narration alpha');
      expect(ar.single.hadeethEncId, 101);
    });
  });

  group('real bundled dataset', () {
    const dir = 'assets/data/hadeethenc-v1';
    late DatasetManifest manifest;
    late List<int> bytes;
    late List<HadeethEncEntry> entries;

    setUp(() {
      manifest = DatasetManifest.fromJson(
        jsonDecode(File('$dir/manifest.json').readAsStringSync())
            as Map<String, dynamic>,
      );
      bytes = File('$dir/hadeethenc.json').readAsBytesSync();
      final decoded = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      entries = [
        for (final e in decoded['entries'] as List<dynamic>)
          HadeethEncEntry.fromJson(e as Map<String, dynamic>),
      ];
    });

    test('manifest verified, checksum matches, versions recorded', () {
      expect(manifest.isVerified, isTrue);
      expect(manifest.licenseRedistributionOk, isTrue);
      expect(sha256.convert(bytes).toString(), manifest.sourceChecksumSha256);
      expect(manifest.datasetVersion, contains('v1.'));
    });

    test('counts: 2328 entries, mostly with Urdu, all Arabic present', () {
      expect(entries, hasLength(2328));
      expect(entries.where((e) => e.matnUr != null), hasLength(2220));
      expect(entries.every((e) => e.matnAr.trim().isNotEmpty), isTrue);
      expect(entries.every((e) => e.titleAr.trim().isNotEmpty), isTrue);
      final ids = entries.map((e) => e.hadeethEncId).toSet();
      expect(ids.length, 2328);
    });

    test('imports into a fresh database', () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final result = await DatasetImporter(db).importHadeethEnc(
        manifest,
        entries,
        actualChecksumSha256: sha256.convert(bytes).toString(),
      );
      expect(result.recordCounts['entries'], 2328);
      final repo = HadeethEncRepository(db);
      expect(await repo.count(), 2328);
      final attribution = await repo.sourceAttribution();
      expect(attribution, isNotNull);
      expect(attribution, contains('v1.'));
    });
  });
}
