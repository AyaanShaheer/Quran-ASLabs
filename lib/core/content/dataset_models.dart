/// Plain data models for on-disk dataset files (see docs/CONTENT_SOURCES.md
/// for the manifest format and docs/CONTENT_VERIFICATION.md for the rules).
///
/// Parsers are deliberately tolerant: malformed entries become empty/zero
/// values so the *verifier* can report precise errors instead of crashing.
library;

class DatasetManifest {
  const DatasetManifest({
    required this.sourceName,
    required this.sourceUrl,
    required this.datasetVersion,
    required this.language,
    required this.edition,
    required this.license,
    required this.licenseTermsSummary,
    required this.licenseReferenceUrl,
    required this.licenseRedistributionOk,
    required this.attributionRequirements,
    required this.importDate,
    required this.sourceChecksumSha256,
    required this.verificationStatus,
    required this.recordCounts,
    required this.numberingScheme,
    required this.restrictions,
    required this.scope,
  });

  final String sourceName;
  final String sourceUrl;
  final String datasetVersion;
  final String language;
  final String edition;
  final String license;

  /// Human-recorded licence terms (from docs/CONTENT_LICENSES.md review).
  /// The importer may register a licence row from these only when the
  /// manifest is 'verified'; empty terms + unknown licence = refusal.
  final String licenseTermsSummary;
  final String licenseReferenceUrl;

  /// Human-recorded verdict: does this licence permit redistribution in-app?
  final bool licenseRedistributionOk;
  final String attributionRequirements;
  final String importDate;
  final String sourceChecksumSha256;

  /// 'pending' | 'verified' | 'rejected'. Import is allowed only for 'verified'.
  final String verificationStatus;
  final Map<String, int> recordCounts;
  final String numberingScheme;
  final List<String> restrictions;

  /// 'full_quran' (default) demands all 114 surahs, all 30 juz boundaries
  /// accounted for by ayah metadata; 'partial' is for test fixtures and
  /// legitimately partial datasets (never presented as complete).
  final String scope;

  bool get isVerified => verificationStatus == 'verified';
  bool get requiresCompleteQuran => scope != 'partial';

  factory DatasetManifest.fromJson(Map<String, dynamic> json) {
    final counts = <String, int>{};
    final rawCounts = json['record_counts'];
    if (rawCounts is Map) {
      for (final entry in rawCounts.entries) {
        if (entry.value is num) {
          counts['${entry.key}'] = (entry.value as num).toInt();
        }
      }
    }
    final rawRestrictions = json['restrictions'];
    return DatasetManifest(
      sourceName: _str(json['source_name']),
      sourceUrl: _str(json['source_url']),
      datasetVersion: _str(json['dataset_version']),
      language: _str(json['language']),
      edition: _str(json['edition']),
      license: _str(json['license']),
      licenseTermsSummary: _str(json['license_terms_summary']),
      licenseReferenceUrl: _str(json['license_reference_url']),
      licenseRedistributionOk: json['license_redistribution_ok'] == true,
      attributionRequirements: _str(json['attribution_requirements']),
      importDate: _str(json['import_date']),
      sourceChecksumSha256: _str(json['source_checksum_sha256']),
      verificationStatus: _str(json['verification_status'], 'pending'),
      recordCounts: counts,
      numberingScheme: _str(json['numbering_scheme']),
      restrictions: [
        if (rawRestrictions is List) ...rawRestrictions.map((e) => '$e'),
      ],
      scope: _str(json['scope'], 'full_quran'),
    );
  }

  static String _str(Object? value, [String fallback = '']) =>
      value == null ? fallback : '$value';

  static int _int(Object? value) => value is num ? value.toInt() : 0;

  static String? _optStr(Object? value) {
    if (value == null) return null;
    final s = '$value';
    return s.isEmpty ? null : s;
  }

  static int? _optInt(Object? value) => value is num ? value.toInt() : null;
}

// ---- Quran file -----------------------------------------------------------

class QuranSurahData {
  const QuranSurahData({
    required this.number,
    required this.nameArabic,
    required this.ayahCount,
    this.nameEnglish,
    this.transliteration,
    this.revelationType,
    this.bismillahText,
  });

  final int number;
  final String nameArabic;
  final int ayahCount;
  final String? nameEnglish;
  final String? transliteration;
  final String? revelationType;

  /// Surah-specific bismillah as recorded by the source (null for 1:1/9).
  final String? bismillahText;

  factory QuranSurahData.fromJson(Map<String, dynamic> json) => QuranSurahData(
    number: DatasetManifest._int(json['number']),
    nameArabic: DatasetManifest._str(json['name_arabic']),
    ayahCount: DatasetManifest._int(json['ayah_count']),
    nameEnglish: DatasetManifest._optStr(json['name_english']),
    transliteration: DatasetManifest._optStr(json['transliteration']),
    revelationType: DatasetManifest._optStr(json['revelation_type']),
    bismillahText: DatasetManifest._optStr(json['bismillah_text']),
  );
}

class QuranAyahData {
  const QuranAyahData({
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    this.juzNumber,
    this.hizbNumber,
    this.pageNumber,
  });

  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final int? juzNumber;
  final int? hizbNumber;
  final int? pageNumber;

  factory QuranAyahData.fromJson(Map<String, dynamic> json) => QuranAyahData(
    surahNumber: DatasetManifest._int(json['surah_number']),
    ayahNumber: DatasetManifest._int(json['ayah_number']),
    arabicText: DatasetManifest._str(json['arabic_text']),
    juzNumber: DatasetManifest._optInt(json['juz_number']),
    hizbNumber: DatasetManifest._optInt(json['hizb_number']),
    pageNumber: DatasetManifest._optInt(json['page_number']),
  );
}

class QuranTranslationData {
  const QuranTranslationData({
    required this.surahNumber,
    required this.ayahNumber,
    required this.languageCode,
    required this.translator,
    required this.translationText,
    this.edition,
  });

  final int surahNumber;
  final int ayahNumber;
  final String languageCode;
  final String translator;
  final String translationText;
  final String? edition;

  factory QuranTranslationData.fromJson(Map<String, dynamic> json) =>
      QuranTranslationData(
        surahNumber: DatasetManifest._int(json['surah_number']),
        ayahNumber: DatasetManifest._int(json['ayah_number']),
        languageCode: DatasetManifest._str(json['language_code']),
        translator: DatasetManifest._str(json['translator']),
        translationText: DatasetManifest._str(json['translation_text']),
        edition: DatasetManifest._optStr(json['edition']),
      );
}

class QuranDatasetFile {
  const QuranDatasetFile({
    required this.surahs,
    required this.ayahs,
    required this.translations,
  });

  final List<QuranSurahData> surahs;
  final List<QuranAyahData> ayahs;
  final List<QuranTranslationData> translations;

  factory QuranDatasetFile.fromJson(Map<String, dynamic> json) =>
      QuranDatasetFile(
        surahs: _list(json['surahs'], QuranSurahData.fromJson),
        ayahs: _list(json['ayahs'], QuranAyahData.fromJson),
        translations: _list(
          json['translations'],
          QuranTranslationData.fromJson,
        ),
      );

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, dynamic>) parse,
  ) => [
    if (raw is List)
      ...raw.whereType<Map>().map((e) => parse(Map<String, dynamic>.from(e))),
  ];
}

// ---- Hadith file ----------------------------------------------------------

class HadithCollectionData {
  const HadithCollectionData({
    required this.id,
    required this.name,
    this.originalName,
    this.description,
    this.edition,
  });

  final String id;
  final String name;
  final String? originalName;
  final String? description;
  final String? edition;

  factory HadithCollectionData.fromJson(Map<String, dynamic> json) =>
      HadithCollectionData(
        id: DatasetManifest._str(json['id']),
        name: DatasetManifest._str(json['name']),
        originalName: DatasetManifest._optStr(json['original_name']),
        description: DatasetManifest._optStr(json['description']),
        edition: DatasetManifest._optStr(json['edition']),
      );
}

class HadithBookData {
  const HadithBookData({
    required this.id,
    required this.collectionId,
    required this.bookNumber,
    this.bookName,
  });

  final String id;
  final String collectionId;
  final int bookNumber;
  final String? bookName;

  factory HadithBookData.fromJson(Map<String, dynamic> json) => HadithBookData(
    id: DatasetManifest._str(json['id']),
    collectionId: DatasetManifest._str(json['collection_id']),
    bookNumber: DatasetManifest._int(json['book_number']),
    bookName: DatasetManifest._optStr(json['book_name']),
  );
}

class HadithChapterData {
  const HadithChapterData({
    required this.id,
    required this.bookId,
    this.chapterNumber,
    this.chapterName,
  });

  final String id;
  final String bookId;
  final int? chapterNumber;
  final String? chapterName;

  factory HadithChapterData.fromJson(Map<String, dynamic> json) =>
      HadithChapterData(
        id: DatasetManifest._str(json['id']),
        bookId: DatasetManifest._str(json['book_id']),
        chapterNumber: DatasetManifest._optInt(json['chapter_number']),
        chapterName: DatasetManifest._optStr(json['chapter_name']),
      );
}

class HadithNarrationData {
  const HadithNarrationData({
    required this.id,
    required this.collectionId,
    required this.bookId,
    required this.referenceNumber,
    required this.numberingScheme,
    this.chapterId,
    this.arabicText,
    this.edition,
  });

  final String id;
  final String collectionId;
  final String bookId;
  final String? chapterId;
  final String referenceNumber;
  final String numberingScheme;
  final String? arabicText;
  final String? edition;

  factory HadithNarrationData.fromJson(Map<String, dynamic> json) =>
      HadithNarrationData(
        id: DatasetManifest._str(json['id']),
        collectionId: DatasetManifest._str(json['collection_id']),
        bookId: DatasetManifest._str(json['book_id']),
        chapterId: DatasetManifest._optStr(json['chapter_id']),
        referenceNumber: DatasetManifest._str(json['reference_number']),
        numberingScheme: DatasetManifest._str(json['numbering_scheme']),
        arabicText: DatasetManifest._optStr(json['arabic_text']),
        edition: DatasetManifest._optStr(json['edition']),
      );
}

class HadithTranslationData {
  const HadithTranslationData({
    required this.narrationId,
    required this.languageCode,
    required this.translator,
    required this.translationText,
  });

  final String narrationId;
  final String languageCode;
  final String translator;
  final String translationText;

  factory HadithTranslationData.fromJson(Map<String, dynamic> json) =>
      HadithTranslationData(
        narrationId: DatasetManifest._str(json['narration_id']),
        languageCode: DatasetManifest._str(json['language_code']),
        translator: DatasetManifest._str(json['translator']),
        translationText: DatasetManifest._str(json['translation_text']),
      );
}

class HadithGradingData {
  const HadithGradingData({
    required this.narrationId,
    required this.grading,
    required this.scholar,
    required this.gradingSource,
    this.edition,
    this.notes,
  });

  final String narrationId;
  final String grading;
  final String scholar;
  final String gradingSource;
  final String? edition;
  final String? notes;

  factory HadithGradingData.fromJson(Map<String, dynamic> json) =>
      HadithGradingData(
        narrationId: DatasetManifest._str(json['narration_id']),
        grading: DatasetManifest._str(json['grading']),
        scholar: DatasetManifest._str(json['scholar']),
        gradingSource: DatasetManifest._str(json['grading_source']),
        edition: DatasetManifest._optStr(json['edition']),
        notes: DatasetManifest._optStr(json['notes']),
      );
}

class HadithDatasetFile {
  const HadithDatasetFile({
    required this.collections,
    required this.books,
    required this.chapters,
    required this.narrations,
    required this.translations,
    required this.gradings,
  });

  final List<HadithCollectionData> collections;
  final List<HadithBookData> books;
  final List<HadithChapterData> chapters;
  final List<HadithNarrationData> narrations;
  final List<HadithTranslationData> translations;
  final List<HadithGradingData> gradings;

  factory HadithDatasetFile.fromJson(Map<String, dynamic> json) =>
      HadithDatasetFile(
        collections: _list(json['collections'], HadithCollectionData.fromJson),
        books: _list(json['books'], HadithBookData.fromJson),
        chapters: _list(json['chapters'], HadithChapterData.fromJson),
        narrations: _list(json['narrations'], HadithNarrationData.fromJson),
        translations: _list(
          json['translations'],
          HadithTranslationData.fromJson,
        ),
        gradings: _list(json['gradings'], HadithGradingData.fromJson),
      );

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, dynamic>) parse,
  ) => [
    if (raw is List)
      ...raw.whereType<Map>().map((e) => parse(Map<String, dynamic>.from(e))),
  ];
}
