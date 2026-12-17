// Integrity tests over the bundled Open-Hadith-Data dataset asset
// (assets/data/hadith-odbl/): structure/counts/licence only — no narration
// text is printed or altered by these assertions.

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/content_verifier.dart';
import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/features/hadith/data/hadith_repository.dart';

const _dir = 'assets/data/hadith-odbl';

void main() {
  late DatasetManifest manifest;
  late HadithDatasetFile dataset;
  late List<int> hadithBytes;

  setUp(() {
    manifest = DatasetManifest.fromJson(
      jsonDecode(File('$_dir/manifest.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    hadithBytes = File('$_dir/hadith.json').readAsBytesSync();
    dataset = HadithDatasetFile.fromJson(
      jsonDecode(utf8.decode(hadithBytes)) as Map<String, dynamic>,
    );
  });

  test('manifest is verified ODbL with matching checksum', () {
    expect(manifest.isVerified, isTrue);
    expect(manifest.licenseRedistributionOk, isTrue);
    expect(manifest.license, contains('Open Database License'));
    expect(
      sha256.convert(hadithBytes).toString(),
      manifest.sourceChecksumSha256,
    );
  });

  test('verification passes; counts match the source CSVs', () {
    final report = const ContentVerifier().verifyHadith(
      manifest,
      dataset,
      actualChecksumSha256: sha256.convert(hadithBytes).toString(),
    );
    expect(report.errors, isEmpty, reason: '${report.errors}');

    expect(dataset.collections, hasLength(2));
    expect(dataset.books, isEmpty);
    expect(dataset.chapters, isEmpty);
    expect(dataset.translations, isEmpty);
    expect(dataset.gradings, isEmpty);
    expect(dataset.narrations, hasLength(12370));
    final bukhari = dataset.narrations
        .where((n) => n.collectionId == 'bukhari')
        .length;
    final muslim = dataset.narrations
        .where((n) => n.collectionId == 'muslim')
        .length;
    expect(bukhari, 7008);
    expect(muslim, 5362);
    expect(manifest.recordCounts['narrations'], 12370);
  });

  test('references are sequential per collection with explicit scheme', () {
    for (final collectionId in ['bukhari', 'muslim']) {
      final refs = dataset.narrations
          .where((n) => n.collectionId == collectionId)
          .map((n) => n.referenceNumber)
          .toList();
      for (var i = 0; i < refs.length; i++) {
        expect(refs[i], '${i + 1}', reason: '$collectionId index $i');
      }
    }
    expect(
      dataset.narrations.every(
        (n) => n.numberingScheme == 'Open-Hadith-Data sequential numbering',
      ),
      isTrue,
    );
    expect(dataset.narrations.every((n) => n.bookId.isEmpty), isTrue);
  });

  test('arabic text is clean: non-empty, no markers, no double spaces', () {
    for (final n in dataset.narrations) {
      final text = n.arabicText!;
      expect(text.trim(), isNotEmpty, reason: n.id);
      expect(text.contains('\u200F'), isFalse, reason: 'marker in ${n.id}');
      expect(text.contains('  '), isFalse, reason: 'double space in ${n.id}');
    }
  });

  test('imports and serves collections via repository', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final result = await DatasetImporter(db).importHadith(
      manifest,
      dataset,
      actualChecksumSha256: sha256.convert(hadithBytes).toString(),
    );
    expect(result.recordCounts['narrations'], 12370);

    final repo = HadithRepository(db);
    final collections = await repo.watchCollections().first;
    expect(collections, hasLength(2));
    final bukhari = collections.firstWhere((c) => c.name == 'Sahih al-Bukhari');
    expect(bukhari.narrationCount, 7008);

    final firstPage = await repo.narrationsPage(
      bukhari.id,
      offset: 0,
      limit: 3,
    );
    expect(firstPage.map((n) => n.referenceNumber), ['1', '2', '3']);
    expect(firstPage.first.arabicText, isNotEmpty);

    final detail = await repo.getNarrationDetail(firstPage.first.id);
    expect(detail, isNotNull);
    expect(detail!.gradings, isEmpty); // remains missing, never invented
    expect(detail.entry.translationsByLanguage, isEmpty);
  });
}
