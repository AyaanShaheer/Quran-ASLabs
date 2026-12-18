// Duas integrity: every curated entry points at real verses in the
// licensed Tanzil dataset, and resolves verbatim through the repository
// (no authored religious text in the duas feature).

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/features/duas/domain/dua_entry.dart';
import 'package:quran_sunnah_companion/features/quran/data/quran_repository.dart';

void main() {
  const dir = 'assets/data/quran-tanzil-1.1';
  late Map<String, String> arabicByRef;
  late Map<int, int> ayahCountBySurah;

  setUpAll(() {
    final decoded = jsonDecode(
      File('$dir/quran.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    arabicByRef = {};
    ayahCountBySurah = {};
    for (final a in decoded['ayahs'] as List<dynamic>) {
      final m = a as Map<String, dynamic>;
      final s = (m['surah_number'] as num).toInt();
      final n = (m['ayah_number'] as num).toInt();
      arabicByRef['$s:$n'] = '${m['arabic_text'] ?? ''}';
      ayahCountBySurah[s] = (ayahCountBySurah[s] ?? 0) + 1;
    }
  });

  test('ids unique, ranges sane, every category populated', () {
    final ids = duaEntries.map((e) => e.id).toSet();
    expect(ids.length, duaEntries.length);
    for (final category in DuaCategory.values) {
      expect(
        duaEntries.where((e) => e.category == category),
        isNotEmpty,
        reason: 'category $category has no duas',
      );
    }
    for (final e in duaEntries) {
      expect(e.ayahStart, greaterThanOrEqualTo(1));
      expect(e.ayahTo, greaterThanOrEqualTo(e.ayahStart));
      expect(e.ayahTo, lessThanOrEqualTo(ayahCountBySurah[e.surahNumber] ?? 0));
    }
  });

  test('every dua verse exists in the Tanzil dataset', () {
    for (final e in duaEntries) {
      for (var a = e.ayahStart; a <= e.ayahTo; a++) {
        expect(
          arabicByRef['${e.surahNumber}:$a'],
          isNotNull,
          reason: '${e.reference} missing from dataset',
        );
        expect(arabicByRef['${e.surahNumber}:$a'], isNotEmpty);
      }
    }
  });

  test('resolves verbatim through QuranRepository after import', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final manifest = DatasetManifest.fromJson(
      jsonDecode(File('$dir/manifest.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    final bytes = File('$dir/quran.json').readAsBytesSync();
    final dataset = QuranDatasetFile.fromJson(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
    await DatasetImporter(db).importQuran(
      manifest,
      dataset,
      actualChecksumSha256: sha256.convert(bytes).toString(),
    );

    final repo = QuranRepository(db);
    for (final e in duaEntries) {
      for (var a = e.ayahStart; a <= e.ayahTo; a++) {
        final ayah = await repo.ayahAt(e.surahNumber, a);
        expect(ayah, isNotNull, reason: '${e.reference} unresolved');
        expect(ayah!.arabicText, arabicByRef['${e.surahNumber}:$a']);
        expect(ayah.translationFor('en'), isNotNull);
        expect(ayah.translationFor('ur'), isNotNull);
      }
    }
  });
}
