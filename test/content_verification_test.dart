// Deterministic content-verification tests (docs/CONTENT_VERIFICATION.md).
// Fixtures are synthetic structural data only — no scripture text.

import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/content_verifier.dart';
import 'package:quran_sunnah_companion/core/content/dataset_models.dart';

import 'fixtures.dart';

const verifier = ContentVerifier();

void main() {
  group('manifest', () {
    test('valid fixture passes (missing checksum is only a warning)', () {
      final report = verifier.verifyManifest(fixtureManifest());
      expect(report.isValid, isTrue);
      expect(report.hasCode('manifest.checksum_missing'), isTrue);
    });

    test('empty required field and bad status are errors', () {
      final bad = DatasetManifest.fromJson({
        'source_name': '',
        'verification_status': 'approved-ish',
      });
      final report = verifier.verifyManifest(bad);
      expect(report.isValid, isFalse);
      expect(report.hasCode('manifest.missing_field'), isTrue);
      expect(report.hasCode('manifest.invalid_status'), isTrue);
    });

    test('checksum mismatch is an error', () {
      final report = verifier.verifyManifest(
        fixtureManifest(checksum: 'abc123'),
        actualChecksumSha256: 'def456',
      );
      expect(report.hasCode('manifest.checksum_mismatch'), isTrue);
    });
  });

  group('quran verification', () {
    test('valid partial fixture passes', () {
      final report = verifier.verifyQuran(
        fixtureManifest(),
        validQuranFixture(),
      );
      expect(report.isValid, isTrue);
    });

    test('full-quran scope requires all 114 surahs', () {
      final report = verifier.verifyQuran(
        fixtureManifest(scope: 'full_quran'),
        validQuranFixture(),
      );
      expect(report.hasCode('surah.missing'), isTrue);
    });

    test('count mismatch, gaps, duplicates and empty text are caught', () {
      final broken = QuranDatasetFile(
        surahs: const [
          QuranSurahData(number: 1, nameArabic: 'Fixture', ayahCount: 3),
          QuranSurahData(number: 1, nameArabic: 'Fixture', ayahCount: 3),
        ],
        ayahs: const [
          QuranAyahData(surahNumber: 1, ayahNumber: 1, arabicText: 'x'),
          QuranAyahData(surahNumber: 1, ayahNumber: 1, arabicText: 'x'),
          QuranAyahData(surahNumber: 1, ayahNumber: 3, arabicText: ''),
          QuranAyahData(surahNumber: 9, ayahNumber: 1, arabicText: 'x'),
        ],
        translations: const [
          QuranTranslationData(
            surahNumber: 1,
            ayahNumber: 1,
            languageCode: 'en',
            translator: '',
            translationText: 'fixture',
          ),
          QuranTranslationData(
            surahNumber: 7,
            ayahNumber: 1,
            languageCode: 'en',
            translator: 'Fixture',
            translationText: 'fixture',
          ),
        ],
      );
      final report = verifier.verifyQuran(
        fixtureManifest(recordCounts: const {}),
        broken,
      );
      expect(report.isValid, isFalse);
      for (final code in [
        'surah.duplicate',
        'ayah.duplicate',
        'ayah.empty_text',
        'ayah.unknown_surah',
        'surah.count_mismatch',
        'translation.missing_attribution',
        'translation.unknown_ayah',
      ]) {
        expect(
          report.hasCode(code),
          isTrue,
          reason: 'expected $code in $report',
        );
      }
    });

    test('manifest record_counts must match actual counts', () {
      final report = verifier.verifyQuran(
        fixtureManifest(recordCounts: const {'ayahs': 99}),
        validQuranFixture(),
      );
      expect(report.hasCode('record_count.mismatch'), isTrue);
    });
  });

  group('hadith verification', () {
    test('valid fixture passes; ungraded narration is allowed', () {
      final report = verifier.verifyHadith(
        fixtureManifest(recordCounts: const {}),
        validHadithFixture(),
      );
      expect(report.isValid, isTrue);
    });

    test(
      'broken references, scheme, attribution and grading source caught',
      () {
        final broken = HadithDatasetFile(
          collections: const [HadithCollectionData(id: 'c1', name: 'Fixture')],
          books: const [
            HadithBookData(id: 'b1', collectionId: 'nope', bookNumber: 1),
          ],
          chapters: const [],
          narrations: const [
            HadithNarrationData(
              id: 'n1',
              collectionId: 'c1',
              bookId: 'b1',
              referenceNumber: '1',
              numberingScheme: '', // missing scheme: error
            ),
            HadithNarrationData(
              id: 'n2',
              collectionId: 'c1',
              bookId: 'b1',
              referenceNumber: '1',
              numberingScheme: '',
            ),
          ],
          translations: const [
            HadithTranslationData(
              narrationId: 'ghost',
              languageCode: 'en',
              translator: '',
              translationText: 'fixture',
            ),
          ],
          gradings: const [
            HadithGradingData(
              narrationId: 'n1',
              grading: 'fixture-grade',
              scholar: '',
              gradingSource: '',
            ),
          ],
        );
        final report = verifier.verifyHadith(
          fixtureManifest(recordCounts: const {}),
          broken,
        );
        expect(report.isValid, isFalse);
        for (final code in [
          'book.unknown_collection',
          'narration.missing_scheme',
          'narration.duplicate_reference',
          'translation.unknown_narration',
          'translation.missing_attribution',
          'grading.missing_scholar',
          'grading.missing_source',
        ]) {
          expect(
            report.hasCode(code),
            isTrue,
            reason: 'expected $code in $report',
          );
        }
      },
    );
  });
}
