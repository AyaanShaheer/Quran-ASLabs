// SYNTHETIC STRUCTURAL FIXTURES ONLY.
//
// Every string below is invented test scaffolding ("fixture ...") used to
// exercise verification/import/search logic. None of it is Quranic or Hadith
// text, and none of it may ever be shipped as content (AGENTS.md rule 4).

import 'package:quran_sunnah_companion/core/content/dataset_models.dart';
import 'package:quran_sunnah_companion/features/hadith/domain/hadeethenc_entry.dart';

DatasetManifest fixtureManifest({
  String status = 'verified',
  String scope = 'partial',
  String sourceName = 'Fixture Source (synthetic)',
  String datasetVersion = 'fixture-1',
  Map<String, int> recordCounts = const {
    'surahs': 2,
    'ayahs': 5,
    'translations': 5,
  },
  String checksum = '',
  String licenseTermsSummary = '',
  bool licenseRedistributionOk = false,
}) {
  return DatasetManifest(
    sourceName: sourceName,
    sourceUrl: 'https://example.invalid/fixture',
    datasetVersion: datasetVersion,
    language: 'en',
    edition: 'Fixture Edition',
    license: 'Fixture Licence v1',
    licenseTermsSummary: licenseTermsSummary,
    licenseReferenceUrl: 'https://example.invalid/fixture-licence',
    licenseRedistributionOk: licenseRedistributionOk,
    attributionRequirements: 'Fixture attribution line',
    importDate: '2026-01-01',
    sourceChecksumSha256: checksum,
    verificationStatus: status,
    recordCounts: recordCounts,
    numberingScheme: 'fixture-scheme',
    restrictions: const [],
    scope: scope,
  );
}

/// Minimal structurally-valid Quran-shaped dataset: 2 surahs, 5 ayahs.
QuranDatasetFile validQuranFixture() {
  return const QuranDatasetFile(
    surahs: [
      QuranSurahData(number: 1, nameArabic: 'FixtureSurahAlpha', ayahCount: 3),
      QuranSurahData(number: 2, nameArabic: 'FixtureSurahBeta', ayahCount: 2),
    ],
    ayahs: [
      QuranAyahData(
        surahNumber: 1,
        ayahNumber: 1,
        arabicText: 'fixture alpha one',
        juzNumber: 1,
      ),
      QuranAyahData(
        surahNumber: 1,
        ayahNumber: 2,
        arabicText: 'fixture alpha two',
        juzNumber: 1,
      ),
      QuranAyahData(
        surahNumber: 1,
        ayahNumber: 3,
        arabicText: 'fixture alpha three',
        juzNumber: 1,
      ),
      QuranAyahData(
        surahNumber: 2,
        ayahNumber: 1,
        arabicText: 'fixture beta one',
        juzNumber: 1,
      ),
      QuranAyahData(
        surahNumber: 2,
        ayahNumber: 2,
        arabicText: 'fixture beta bright two',
        juzNumber: 1,
      ),
    ],
    translations: [
      QuranTranslationData(
        surahNumber: 1,
        ayahNumber: 1,
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture translation calm dawn',
      ),
      QuranTranslationData(
        surahNumber: 1,
        ayahNumber: 2,
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture translation quiet river',
      ),
      QuranTranslationData(
        surahNumber: 1,
        ayahNumber: 3,
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture translation bright morning',
      ),
      QuranTranslationData(
        surahNumber: 2,
        ayahNumber: 1,
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture translation silver valley',
      ),
      QuranTranslationData(
        surahNumber: 2,
        ayahNumber: 2,
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture translation bright harbour',
      ),
    ],
  );
}

HadithDatasetFile validHadithFixture() {
  return const HadithDatasetFile(
    collections: [
      HadithCollectionData(
        id: 'fixture-collection',
        name: 'Fixture Collection',
      ),
    ],
    books: [
      HadithBookData(
        id: 'fixture-book-1',
        collectionId: 'fixture-collection',
        bookNumber: 1,
        bookName: 'Fixture Book',
      ),
    ],
    chapters: [
      HadithChapterData(
        id: 'fixture-chapter-1',
        bookId: 'fixture-book-1',
        chapterNumber: 1,
        chapterName: 'Fixture Chapter',
      ),
    ],
    narrations: [
      HadithNarrationData(
        id: 'n1',
        collectionId: 'fixture-collection',
        bookId: 'fixture-book-1',
        chapterId: 'fixture-chapter-1',
        referenceNumber: '1',
        numberingScheme: 'fixture-scheme',
        arabicText: 'fixture narration alpha text',
      ),
      HadithNarrationData(
        id: 'n2',
        collectionId: 'fixture-collection',
        bookId: 'fixture-book-1',
        referenceNumber: '2',
        numberingScheme: 'fixture-scheme',
        // arabicText intentionally null: sources may lack Arabic.
      ),
    ],
    translations: [
      HadithTranslationData(
        narrationId: 'n1',
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture narration translation one',
      ),
      HadithTranslationData(
        narrationId: 'n2',
        languageCode: 'en',
        translator: 'Fixture Translator',
        translationText: 'fixture narration translation two',
      ),
    ],
    gradings: [
      HadithGradingData(
        narrationId: 'n1',
        grading: 'fixture-grade-a',
        scholar: 'Fixture Scholar',
        gradingSource: 'Fixture Grading Source',
      ),
      // n2 deliberately ungraded: missing grading must stay missing.
    ],
  );
}

/// Synthetic HadeethEnc-shaped entries for widget tests (not scripture).
List<HadeethEncEntry> fixtureHadeethEncEntries() => const [
  HadeethEncEntry(
    hadeethEncId: 101,
    titleAr: 'FixtureTitleAlphaArabic',
    titleEn: 'Fixture title alpha',
    matnAr: 'fixture arabic narration alpha',
    matnEn: 'fixture english narration alpha',
    gradeEn: '[Authentic]',
    takhrijEn: '[Agreed upon]',
  ),
  HadeethEncEntry(
    hadeethEncId: 102,
    titleAr: 'FixtureTitleBetaArabic',
    matnAr: 'fixture arabic narration beta',
    matnEn: 'fixture english narration beta',
  ),
];
