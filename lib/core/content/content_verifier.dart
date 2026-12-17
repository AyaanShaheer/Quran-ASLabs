import 'dataset_models.dart';

/// Deterministic dataset verification (docs/CONTENT_VERIFICATION.md).
///
/// Pure functions over parsed models: no I/O, no database. The verifier
/// *rejects*; it never rewrites religious text to make a dataset pass.

enum IssueSeverity { error, warning }

class VerificationIssue {
  const VerificationIssue(this.severity, this.code, this.message);

  final IssueSeverity severity;

  /// Stable machine-readable code (asserted in tests).
  final String code;
  final String message;

  @override
  String toString() => '[${severity.name}] $code: $message';
}

class VerificationReport {
  VerificationReport(List<VerificationIssue> issues)
    : issues = List.unmodifiable(issues);

  final List<VerificationIssue> issues;

  bool get isValid => !issues.any((i) => i.severity == IssueSeverity.error);
  List<VerificationIssue> get errors =>
      issues.where((i) => i.severity == IssueSeverity.error).toList();
  List<VerificationIssue> get warnings =>
      issues.where((i) => i.severity == IssueSeverity.warning).toList();

  bool hasCode(String code) => issues.any((i) => i.code == code);
}

class ContentVerifier {
  const ContentVerifier();

  VerificationReport verifyManifest(
    DatasetManifest manifest, {
    String? actualChecksumSha256,
  }) {
    final issues = <VerificationIssue>[];
    void err(String code, String msg) =>
        issues.add(VerificationIssue(IssueSeverity.error, code, msg));
    void warn(String code, String msg) =>
        issues.add(VerificationIssue(IssueSeverity.warning, code, msg));

    final required = <String, String>{
      'source_name': manifest.sourceName,
      'source_url': manifest.sourceUrl,
      'dataset_version': manifest.datasetVersion,
      'language': manifest.language,
      'license': manifest.license,
      'attribution_requirements': manifest.attributionRequirements,
    };
    required.forEach((field, value) {
      if (value.trim().isEmpty) {
        err('manifest.missing_field', 'Manifest field "$field" is empty.');
      }
    });
    if (!{
      'pending',
      'verified',
      'rejected',
    }.contains(manifest.verificationStatus)) {
      err(
        'manifest.invalid_status',
        'verification_status "${manifest.verificationStatus}" is not '
            'pending|verified|rejected.',
      );
    }
    if (manifest.sourceChecksumSha256.isNotEmpty &&
        actualChecksumSha256 != null &&
        manifest.sourceChecksumSha256 != actualChecksumSha256) {
      err(
        'manifest.checksum_mismatch',
        'Dataset checksum $actualChecksumSha256 does not match manifest '
            '${manifest.sourceChecksumSha256}.',
      );
    } else if (manifest.sourceChecksumSha256.isEmpty) {
      warn(
        'manifest.checksum_missing',
        'No source checksum recorded in manifest (allowed where the source '
            'provides none, but integrity then rests on the other checks).',
      );
    }
    return VerificationReport(issues);
  }

  VerificationReport verifyQuran(
    DatasetManifest manifest,
    QuranDatasetFile data, {
    String? actualChecksumSha256,
  }) {
    final issues = [
      ...verifyManifest(
        manifest,
        actualChecksumSha256: actualChecksumSha256,
      ).issues,
    ];
    void err(String code, String msg) =>
        issues.add(VerificationIssue(IssueSeverity.error, code, msg));

    // Surahs: unique, in range, named, declared counts sane.
    final surahByNumber = <int, QuranSurahData>{};
    for (final surah in data.surahs) {
      if (surah.number < 1 || surah.number > 114) {
        err(
          'surah.out_of_range',
          'Surah number ${surah.number} not in 1..114.',
        );
        continue;
      }
      if (surahByNumber.containsKey(surah.number)) {
        err('surah.duplicate', 'Duplicate surah ${surah.number}.');
      }
      surahByNumber[surah.number] = surah;
      if (surah.nameArabic.trim().isEmpty) {
        err('surah.missing_name', 'Surah ${surah.number} has no Arabic name.');
      }
      if (surah.bismillahText != null && surah.bismillahText!.trim().isEmpty) {
        err(
          'surah.bismillah_empty',
          'Surah ${surah.number} has an empty (non-null) bismillah.',
        );
      }
      if (surah.ayahCount < 1) {
        err(
          'surah.count_invalid',
          'Surah ${surah.number} declares ayah_count ${surah.ayahCount}.',
        );
      }
    }
    if (surahByNumber.isEmpty) {
      err('surah.missing', 'Dataset contains no surahs.');
    }
    if (manifest.requiresCompleteQuran) {
      final missing = [
        for (var n = 1; n <= 114; n++)
          if (!surahByNumber.containsKey(n)) n,
      ];
      if (missing.isNotEmpty) {
        err(
          'surah.missing',
          'Full-Quran dataset is missing surahs: ${missing.join(', ')}.',
        );
      }
    }

    // Ayahs: known surah, non-empty text, unique, contiguous, juz in range,
    // per-surah totals match the declared ayah_count.
    final ayahNumbersBySurah = <int, Set<int>>{};
    final seenAyahs = <String>{};
    final juzPresent = <int>{};
    for (final ayah in data.ayahs) {
      final key = '${ayah.surahNumber}:${ayah.ayahNumber}';
      if (!surahByNumber.containsKey(ayah.surahNumber)) {
        err('ayah.unknown_surah', 'Ayah $key references an unknown surah.');
      }
      if (!seenAyahs.add(key)) {
        err('ayah.duplicate', 'Duplicate ayah $key.');
      }
      if (ayah.arabicText.trim().isEmpty) {
        err('ayah.empty_text', 'Ayah $key has empty Arabic text.');
      }
      if (ayah.ayahNumber < 1) {
        err('ayah.number_invalid', 'Ayah $key has invalid ayah number.');
      }
      if (ayah.juzNumber != null) {
        if (ayah.juzNumber! < 1 || ayah.juzNumber! > 30) {
          err(
            'ayah.juz_range',
            'Ayah $key juz ${ayah.juzNumber} not in 1..30.',
          );
        } else {
          juzPresent.add(ayah.juzNumber!);
        }
      }
      ayahNumbersBySurah
          .putIfAbsent(ayah.surahNumber, () => {})
          .add(ayah.ayahNumber);
    }
    surahByNumber.forEach((number, surah) {
      final present = ayahNumbersBySurah[number] ?? const <int>{};
      if (present.length != surah.ayahCount) {
        err(
          'surah.count_mismatch',
          'Surah $number declares ${surah.ayahCount} ayahs but '
              '${present.length} are present.',
        );
        return;
      }
      for (var n = 1; n <= surah.ayahCount; n++) {
        if (!present.contains(n)) {
          err(
            'ayah.non_contiguous',
            'Surah $number is missing ayah $n (numbering must be contiguous).',
          );
          break;
        }
      }
    });
    if (manifest.requiresCompleteQuran && juzPresent.length != 30) {
      final missingJuz = [
        for (var j = 1; j <= 30; j++)
          if (!juzPresent.contains(j)) j,
      ];
      err(
        'ayah.juz_missing',
        'Full-Quran dataset has no ayahs for juz: ${missingJuz.join(', ')}.',
      );
    }

    // Translations: known ayah, attribution present, text present, unique.
    final seenTranslations = <String>{};
    for (final tr in data.translations) {
      final key = '${tr.surahNumber}:${tr.ayahNumber}';
      if (!seenAyahs.contains(key)) {
        err(
          'translation.unknown_ayah',
          'Translation references unknown ayah $key.',
        );
      }
      if (tr.translationText.trim().isEmpty) {
        err('translation.empty_text', 'Translation for $key is empty.');
      }
      if (tr.translator.trim().isEmpty || tr.languageCode.trim().isEmpty) {
        err(
          'translation.missing_attribution',
          'Translation for $key lacks translator/language attribution.',
        );
      }
      if (!seenTranslations.add('$key:${tr.languageCode}')) {
        err(
          'translation.duplicate',
          'Duplicate ${tr.languageCode} translation for $key.',
        );
      }
    }

    _checkRecordCounts(manifest, issues, {
      'surahs': data.surahs.length,
      'ayahs': data.ayahs.length,
      'translations': data.translations.length,
    });
    return VerificationReport(issues);
  }

  VerificationReport verifyHadith(
    DatasetManifest manifest,
    HadithDatasetFile data, {
    String? actualChecksumSha256,
  }) {
    final issues = [
      ...verifyManifest(
        manifest,
        actualChecksumSha256: actualChecksumSha256,
      ).issues,
    ];
    void err(String code, String msg) =>
        issues.add(VerificationIssue(IssueSeverity.error, code, msg));
    void warn(String code, String msg) =>
        issues.add(VerificationIssue(IssueSeverity.warning, code, msg));

    final collectionIds = <String>{};
    for (final c in data.collections) {
      if (!collectionIds.add(c.id) || c.id.isEmpty) {
        err('collection.duplicate', 'Duplicate/empty collection id "${c.id}".');
      }
      if (c.name.trim().isEmpty) {
        err('collection.missing_name', 'Collection "${c.id}" has no name.');
      }
    }
    if (collectionIds.isEmpty) {
      err('collection.missing', 'Dataset contains no collections.');
    }

    final bookIds = <String>{};
    final bookKeys = <String>{};
    for (final b in data.books) {
      if (!bookIds.add(b.id) || b.id.isEmpty) {
        err('book.duplicate', 'Duplicate/empty book id "${b.id}".');
      }
      if (!collectionIds.contains(b.collectionId)) {
        err(
          'book.unknown_collection',
          'Book "${b.id}" references unknown collection "${b.collectionId}".',
        );
      }
      if (!bookKeys.add('${b.collectionId}:${b.bookNumber}')) {
        err(
          'book.duplicate',
          'Duplicate book number ${b.bookNumber} in "${b.collectionId}".',
        );
      }
    }

    final chapterIds = <String>{};
    for (final ch in data.chapters) {
      if (!chapterIds.add(ch.id) || ch.id.isEmpty) {
        err('chapter.duplicate', 'Duplicate/empty chapter id "${ch.id}".');
      }
      if (!bookIds.contains(ch.bookId)) {
        err(
          'chapter.unknown_book',
          'Chapter "${ch.id}" references unknown book "${ch.bookId}".',
        );
      }
    }

    final narrationIds = <String>{};
    final narrationRefs = <String>{};
    for (final n in data.narrations) {
      if (!narrationIds.add(n.id) || n.id.isEmpty) {
        err('narration.duplicate', 'Duplicate/empty narration id "${n.id}".');
      }
      if (!collectionIds.contains(n.collectionId)) {
        err(
          'narration.unknown_collection',
          'Narration "${n.id}" references unknown collection "${n.collectionId}".',
        );
      }
      // Empty bookId = source provides no book structure (allowed; flat).
      if (n.bookId.isNotEmpty && !bookIds.contains(n.bookId)) {
        err(
          'narration.unknown_book',
          'Narration "${n.id}" references unknown book "${n.bookId}".',
        );
      }
      if (n.chapterId != null && !chapterIds.contains(n.chapterId)) {
        err(
          'narration.unknown_chapter',
          'Narration "${n.id}" references unknown chapter "${n.chapterId}".',
        );
      }
      if (n.referenceNumber.trim().isEmpty) {
        err(
          'narration.missing_reference',
          'Narration "${n.id}" has no reference number.',
        );
      }
      if (n.numberingScheme.trim().isEmpty) {
        err(
          'narration.missing_scheme',
          'Narration "${n.id}" has no explicit numbering scheme.',
        );
      }
      if (n.arabicText != null && n.arabicText!.trim().isEmpty) {
        err(
          'narration.empty_arabic',
          'Narration "${n.id}" has empty (non-null) Arabic text.',
        );
      }
      final refKey =
          '${n.collectionId}:${n.referenceNumber}:${n.numberingScheme}';
      if (!narrationRefs.add(refKey)) {
        err(
          'narration.duplicate_reference',
          'Duplicate narration reference $refKey — needs human review, '
              'never silent de-duplication.',
        );
      }
    }

    final seenTranslations = <String>{};
    for (final tr in data.translations) {
      if (!narrationIds.contains(tr.narrationId)) {
        err(
          'translation.unknown_narration',
          'Translation references unknown narration "${tr.narrationId}".',
        );
      }
      if (tr.translationText.trim().isEmpty) {
        err(
          'translation.empty_text',
          'Translation for "${tr.narrationId}" is empty.',
        );
      }
      if (tr.translator.trim().isEmpty || tr.languageCode.trim().isEmpty) {
        err(
          'translation.missing_attribution',
          'Translation for "${tr.narrationId}" lacks attribution.',
        );
      }
      if (!seenTranslations.add('${tr.narrationId}:${tr.languageCode}')) {
        err(
          'translation.duplicate',
          'Duplicate ${tr.languageCode} translation for "${tr.narrationId}".',
        );
      }
    }

    // Gradings: every row must name scholar + source. Missing grading for a
    // narration is NOT an error — it stays missing downstream.
    final seenGradings = <String>{};
    for (final g in data.gradings) {
      if (!narrationIds.contains(g.narrationId)) {
        err(
          'grading.unknown_narration',
          'Grading references unknown narration "${g.narrationId}".',
        );
      }
      if (g.grading.trim().isEmpty) {
        err('grading.empty', 'Grading for "${g.narrationId}" is empty.');
      }
      if (g.scholar.trim().isEmpty) {
        err(
          'grading.missing_scholar',
          'Grading for "${g.narrationId}" lacks a scholar.',
        );
      }
      if (g.gradingSource.trim().isEmpty) {
        err(
          'grading.missing_source',
          'Grading for "${g.narrationId}" lacks a grading source.',
        );
      }
      if (!seenGradings.add('${g.narrationId}:${g.scholar}:${g.grading}')) {
        warn(
          'grading.duplicate',
          'Duplicate grading row for "${g.narrationId}" by ${g.scholar}.',
        );
      }
    }

    _checkRecordCounts(manifest, issues, {
      'collections': data.collections.length,
      'books': data.books.length,
      'chapters': data.chapters.length,
      'narrations': data.narrations.length,
      'translations': data.translations.length,
      'gradings': data.gradings.length,
    });
    return VerificationReport(issues);
  }

  void _checkRecordCounts(
    DatasetManifest manifest,
    List<VerificationIssue> issues,
    Map<String, int> actual,
  ) {
    actual.forEach((key, value) {
      final declared = manifest.recordCounts[key];
      if (declared != null && declared != value) {
        issues.add(
          VerificationIssue(
            IssueSeverity.error,
            'record_count.mismatch',
            'Manifest declares $key=$declared but dataset has $value.',
          ),
        );
      }
    });
  }
}
