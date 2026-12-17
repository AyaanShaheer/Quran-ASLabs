// Integrity tests over the bundled, verified Quran dataset asset
// (assets/data/quran-tanzil-1.1/). These assert structure/counts/metadata
// only — they never print or alter scripture text.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/content_verifier.dart';
import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/features/quran/data/quran_repository.dart';

const _dir = 'assets/data/quran-tanzil-1.1';

void main() {
  late DatasetManifest manifest;
  late QuranDatasetFile dataset;
  late List<int> quranBytes;

  setUp(() {
    final manifestMap = jsonDecode(
      File('$_dir/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    manifest = DatasetManifest.fromJson(manifestMap);
    quranBytes = File('$_dir/quran.json').readAsBytesSync();
    dataset = QuranDatasetFile.fromJson(
      jsonDecode(utf8.decode(quranBytes)) as Map<String, dynamic>,
    );
  });

  test('manifest is verified, checksum matches the bundled file', () {
    expect(manifest.isVerified, isTrue);
    expect(manifest.requiresCompleteQuran, isTrue);
    expect(
      sha256.convert(quranBytes).toString(),
      manifest.sourceChecksumSha256,
    );
    expect(manifest.licenseRedistributionOk, isTrue);
  });

  test('full-scope verification passes with zero errors', () {
    final report = const ContentVerifier().verifyQuran(
      manifest,
      dataset,
      actualChecksumSha256: sha256.convert(quranBytes).toString(),
    );
    expect(report.errors, isEmpty, reason: '${report.errors}');
    expect(report.isValid, isTrue);
  });

  test('counts: 114 surahs, 6236 ayahs, en+ur translation per ayah', () {
    expect(dataset.surahs, hasLength(114));
    expect(dataset.ayahs, hasLength(6236));
    expect(dataset.translations, hasLength(12472));
    final byLanguage = <String, int>{};
    final translators = <String, Set<String>>{};
    for (final tr in dataset.translations) {
      byLanguage[tr.languageCode] = (byLanguage[tr.languageCode] ?? 0) + 1;
      translators.putIfAbsent(tr.languageCode, () => {}).add(tr.translator);
      expect(tr.translationText.trim(), isNotEmpty);
    }
    expect(byLanguage, {'en': 6236, 'ur': 6236});
    expect(translators['en'], {'Saheeh International'});
    expect(translators['ur'], {'Fateh Muhammad Jalandhry'});
    expect(dataset.ayahs.every((a) => a.arabicText.trim().isNotEmpty), isTrue);
  });

  test('metadata spot checks (names, counts, revelation, juz, page)', () {
    final surah2 = dataset.surahs.firstWhere((s) => s.number == 2);
    expect(surah2.ayahCount, 286);
    expect(surah2.transliteration, 'Al-Baqara');
    expect(surah2.revelationType, 'Medinan');
    final surah1 = dataset.surahs.firstWhere((s) => s.number == 1);
    expect(surah1.revelationType, 'Meccan');

    QuranAyahData ayah(int s, int a) => dataset.ayahs.firstWhere(
      (x) => x.surahNumber == s && x.ayahNumber == a,
    );
    expect(ayah(2, 141).juzNumber, 1);
    expect(
      ayah(2, 142).juzNumber,
      2,
    ); // juz 2 starts at 2:142 (Tanzil metadata)
    expect(ayah(67, 1).juzNumber, 29);
    expect(ayah(1, 1).pageNumber, 1);
    expect(ayah(2, 1).pageNumber, 2);
  });

  test(
    'bismillah: present for 112 surahs, absent for 1 and 9, surah-specific',
    () {
      final withBismillah = dataset.surahs
          .where((s) => s.bismillahText != null)
          .length;
      expect(withBismillah, 112);
      expect(
        dataset.surahs.firstWhere((s) => s.number == 1).bismillahText,
        isNull,
      );
      expect(
        dataset.surahs.firstWhere((s) => s.number == 9).bismillahText,
        isNull,
      );
      // Surahs 95/97 carry a distinct (shadda) form in the Tanzil source —
      // the dataset must preserve it, not copy 1:1.
      final firstAyahText = dataset.ayahs
          .firstWhere((a) => a.surahNumber == 1 && a.ayahNumber == 1)
          .arabicText;
      final b95 = dataset.surahs
          .firstWhere((s) => s.number == 95)
          .bismillahText;
      expect(b95, isNotNull);
      expect(b95, isNot(firstAyahText));
    },
  );

  test(
    'imports into a fresh database and serves surah 2 via repository',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final result = await DatasetImporter(db).importQuran(
        manifest,
        dataset,
        actualChecksumSha256: sha256.convert(quranBytes).toString(),
      );
      expect(result.recordCounts['ayahs'], 6236);

      final repo = QuranRepository(db);
      final detail = await repo.getSurahDetail(2);
      expect(detail, isNotNull);
      expect(detail!.ayahs, hasLength(286));
      expect(detail.ayahs.first.translationFor('en'), isNotEmpty);
      expect(detail.ayahs.first.translationFor('ur'), isNotEmpty);
      expect(detail.surah.bismillahText, isNotNull);

      final juzSummaries = await repo.getJuzSummaries();
      expect(juzSummaries, hasLength(30));
      expect(juzSummaries[1].startReference, '2:142');
    },
  );
}
