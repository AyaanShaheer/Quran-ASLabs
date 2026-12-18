import 'package:drift/drift.dart';

import '../database/app_database.dart' hide HadeethEncEntry;
import '../../features/hadith/domain/hadeethenc_entry.dart';
import 'content_verifier.dart';
import 'dataset_models.dart';

/// Raised when an import is refused. Carries every blocking issue so the
/// caller (tool CLI / tests) can print them verbatim.
class DatasetImportException implements Exception {
  DatasetImportException(this.message, [this.issues = const []]);

  final String message;
  final List<VerificationIssue> issues;

  @override
  String toString() {
    final buffer = StringBuffer(message);
    for (final issue in issues) {
      buffer.write('\n  $issue');
    }
    return buffer.toString();
  }
}

class ImportResult {
  const ImportResult({required this.sourceId, required this.recordCounts});

  final int sourceId;
  final Map<String, int> recordCounts;
}

/// Transactional dataset import into [AppDatabase].
///
/// Gates, in order: manifest verification status must be 'verified'; the
/// dataset must pass [ContentVerifier]; the licence named in the manifest
/// must be registered — pre-seeded, or recorded in the verified manifest
/// with its terms (see docs/CONTENT_LICENSES.md; terms are entered by a
/// human after review, never inferred by the importer). Any failure aborts
/// the whole transaction: the database is left untouched.
///
/// Row IDs are assigned explicitly and deterministically (surahs use their
/// edition number; other tables use encounter-order sequences) so inserts
/// can be batched — a full Quran import (18k+ rows) completes quickly
/// enough for first-launch seeding.
class DatasetImporter {
  DatasetImporter(this._db);

  final AppDatabase _db;

  Future<ImportResult> importQuran(
    DatasetManifest manifest,
    QuranDatasetFile data, {
    String? actualChecksumSha256,
  }) async {
    _requireVerified(manifest);
    final report = const ContentVerifier().verifyQuran(
      manifest,
      data,
      actualChecksumSha256: actualChecksumSha256,
    );
    _requireValid('Quran dataset', report);

    return _db.transaction(() async {
      final sourceId = await _insertSource(manifest);
      final licenseId = await _resolveLicense(manifest);

      await _db.batch((batch) {
        batch.insertAll(_db.surahs, [
          for (final surah in data.surahs)
            SurahsCompanion.insert(
              // Edition number doubles as the row id (unique per source,
              // and a single bundled dataset is imported per source).
              id: Value(surah.number),
              sourceId: sourceId,
              number: surah.number,
              nameArabic: surah.nameArabic,
              ayahCount: surah.ayahCount,
              nameEnglish: Value(surah.nameEnglish),
              transliteration: Value(surah.transliteration),
              revelationType: Value(surah.revelationType),
              bismillahText: Value(surah.bismillahText),
            ),
        ]);

        final ayahIdByRef = <String, int>{};
        var nextAyahId = 1;
        final ayahCompanions = <AyahsCompanion>[];
        for (final ayah in data.ayahs) {
          final id = nextAyahId++;
          ayahIdByRef['${ayah.surahNumber}:${ayah.ayahNumber}'] = id;
          ayahCompanions.add(
            AyahsCompanion.insert(
              id: Value(id),
              surahId: ayah.surahNumber,
              sourceId: sourceId,
              ayahNumber: ayah.ayahNumber,
              arabicText: ayah.arabicText,
              datasetVersion: manifest.datasetVersion,
              juzNumber: Value(ayah.juzNumber),
              hizbNumber: Value(ayah.hizbNumber),
              pageNumber: Value(ayah.pageNumber),
            ),
          );
        }
        batch.insertAll(_db.ayahs, ayahCompanions);

        batch.insertAll(_db.translations, [
          for (final tr in data.translations)
            TranslationsCompanion.insert(
              ayahId: ayahIdByRef['${tr.surahNumber}:${tr.ayahNumber}']!,
              sourceId: sourceId,
              licenseId: licenseId,
              languageCode: tr.languageCode,
              translator: tr.translator,
              translationText: tr.translationText,
              edition: Value(tr.edition),
            ),
        ]);
      });

      return ImportResult(
        sourceId: sourceId,
        recordCounts: {
          'surahs': data.surahs.length,
          'ayahs': data.ayahs.length,
          'translations': data.translations.length,
        },
      );
    });
  }

  Future<ImportResult> importHadith(
    DatasetManifest manifest,
    HadithDatasetFile data, {
    String? actualChecksumSha256,
  }) async {
    _requireVerified(manifest);
    final report = const ContentVerifier().verifyHadith(
      manifest,
      data,
      actualChecksumSha256: actualChecksumSha256,
    );
    _requireValid('Hadith dataset', report);

    return _db.transaction(() async {
      final sourceId = await _insertSource(manifest);
      final licenseId = await _resolveLicense(manifest);

      final collectionIds = <String, int>{};
      final bookIds = <String, int>{};
      final chapterIds = <String, int>{};
      final narrationIds = <String, int>{};
      var nextCollectionId = 1;
      var nextBookId = 1;
      var nextChapterId = 1;
      var nextNarrationId = 1;

      await _db.batch((batch) {
        batch.insertAll(_db.hadithCollections, [
          for (final c in data.collections)
            HadithCollectionsCompanion.insert(
              id: Value(nextCollectionId),
              sourceId: sourceId,
              name: c.name,
              originalName: Value(c.originalName),
              description: Value(c.description),
              edition: Value(c.edition),
            )..also((_) => collectionIds[c.id] = nextCollectionId++),
        ]);

        batch.insertAll(_db.hadithBooks, [
          for (final b in data.books)
            HadithBooksCompanion.insert(
              id: Value(nextBookId),
              collectionId: collectionIds[b.collectionId]!,
              sourceId: sourceId,
              bookNumber: b.bookNumber,
              bookName: Value(b.bookName),
            )..also((_) => bookIds[b.id] = nextBookId++),
        ]);

        batch.insertAll(_db.hadithChapters, [
          for (final ch in data.chapters)
            HadithChaptersCompanion.insert(
              id: Value(nextChapterId),
              bookId: bookIds[ch.bookId]!,
              sourceId: sourceId,
              chapterNumber: Value(ch.chapterNumber),
              chapterName: Value(ch.chapterName),
            )..also((_) => chapterIds[ch.id] = nextChapterId++),
        ]);

        batch.insertAll(_db.hadithNarrations, [
          for (final n in data.narrations)
            HadithNarrationsCompanion.insert(
              id: Value(nextNarrationId),
              collectionId: collectionIds[n.collectionId]!,
              bookId: n.bookId.isEmpty
                  ? const Value.absent()
                  : Value(bookIds[n.bookId]),
              chapterId: n.chapterId == null
                  ? const Value.absent()
                  : Value(chapterIds[n.chapterId]),
              sourceId: sourceId,
              referenceNumber: n.referenceNumber,
              numberingScheme: n.numberingScheme,
              edition: Value(n.edition),
              arabicText: Value(n.arabicText),
            )..also((_) => narrationIds[n.id] = nextNarrationId++),
        ]);

        batch.insertAll(_db.hadithTranslations, [
          for (final tr in data.translations)
            HadithTranslationsCompanion.insert(
              narrationId: narrationIds[tr.narrationId]!,
              sourceId: sourceId,
              licenseId: licenseId,
              languageCode: tr.languageCode,
              translator: tr.translator,
              translationText: tr.translationText,
            ),
        ]);

        batch.insertAll(_db.hadithGradings, [
          for (final g in data.gradings)
            HadithGradingsCompanion.insert(
              narrationId: narrationIds[g.narrationId]!,
              grading: g.grading,
              scholar: g.scholar,
              gradingSource: g.gradingSource,
              edition: Value(g.edition),
              notes: Value(g.notes),
            ),
        ]);
      });

      return ImportResult(
        sourceId: sourceId,
        recordCounts: {
          'collections': data.collections.length,
          'books': data.books.length,
          'chapters': data.chapters.length,
          'narrations': data.narrations.length,
          'translations': data.translations.length,
          'gradings': data.gradings.length,
        },
      );
    });
  }

  /// Imports HadeethEnc selected narrations (verbatim republication under
  /// the HadeethEnc Terms and Policies — see manifest licence fields).
  Future<ImportResult> importHadeethEnc(
    DatasetManifest manifest,
    List<HadeethEncEntry> entries, {
    String? actualChecksumSha256,
  }) async {
    _requireVerified(manifest);
    if (actualChecksumSha256 != null &&
        manifest.sourceChecksumSha256.isNotEmpty &&
        actualChecksumSha256 != manifest.sourceChecksumSha256) {
      throw DatasetImportException(
        'HadeethEnc dataset checksum mismatch: manifest '
        '${manifest.sourceChecksumSha256} vs actual $actualChecksumSha256.',
      );
    }
    if (entries.any((e) => e.matnAr.trim().isEmpty)) {
      throw DatasetImportException(
        'HadeethEnc dataset contains an entry with empty Arabic text.',
      );
    }
    return _db.transaction(() async {
      final sourceId = await _insertSource(manifest);
      await _resolveLicense(manifest);
      await _db.batch((batch) {
        batch.insertAll(_db.hadeethEncEntries, [
          for (final e in entries)
            HadeethEncEntriesCompanion.insert(
              hadeethEncId: e.hadeethEncId,
              titleAr: e.titleAr,
              matnAr: e.matnAr,
              titleEn: Value(e.titleEn),
              titleUr: Value(e.titleUr),
              matnEn: Value(e.matnEn),
              matnUr: Value(e.matnUr),
              explanationAr: Value(e.explanationAr),
              explanationEn: Value(e.explanationEn),
              explanationUr: Value(e.explanationUr),
              benefitsAr: Value(e.benefitsAr),
              benefitsEn: Value(e.benefitsEn),
              benefitsUr: Value(e.benefitsUr),
              gradeAr: Value(e.gradeAr),
              gradeEn: Value(e.gradeEn),
              gradeUr: Value(e.gradeUr),
              takhrijAr: Value(e.takhrijAr),
              takhrijEn: Value(e.takhrijEn),
              takhrijUr: Value(e.takhrijUr),
              link: Value(e.link),
            ),
        ]);
      });
      return ImportResult(
        sourceId: sourceId,
        recordCounts: {
          'entries': entries.length,
          'entries_with_ur': entries.where((e) => e.matnUr != null).length,
        },
      );
    });
  }

  void _requireVerified(DatasetManifest manifest) {
    if (!manifest.isVerified) {
      throw DatasetImportException(
        'Refusing to import "${manifest.sourceName}": manifest '
        'verification_status is "${manifest.verificationStatus}", not '
        '"verified". Record the licence review in '
        'docs/CONTENT_LICENSES.md first.',
      );
    }
  }

  void _requireValid(String what, VerificationReport report) {
    if (!report.isValid) {
      throw DatasetImportException(
        '$what failed verification (${report.errors.length} error(s)):',
        report.errors,
      );
    }
  }

  Future<int> _insertSource(DatasetManifest manifest) async {
    final existing =
        await (_db.select(_db.sources)..where(
              (t) =>
                  t.name.equals(manifest.sourceName) &
                  t.datasetVersion.equals(manifest.datasetVersion),
            ))
            .getSingleOrNull();
    if (existing != null) {
      throw DatasetImportException(
        'Source "${manifest.sourceName}" v${manifest.datasetVersion} is '
        'already imported (source id ${existing.id}).',
      );
    }
    final licenseId = await _resolveLicense(manifest);
    final row = await _db
        .into(_db.sources)
        .insertReturning(
          SourcesCompanion.insert(
            name: manifest.sourceName,
            datasetVersion: manifest.datasetVersion,
            language: manifest.language,
            licenseId: licenseId,
            attribution: manifest.attributionRequirements,
            url: Value(manifest.sourceUrl.isEmpty ? null : manifest.sourceUrl),
            edition: Value(manifest.edition.isEmpty ? null : manifest.edition),
            checksum: Value(
              manifest.sourceChecksumSha256.isEmpty
                  ? null
                  : manifest.sourceChecksumSha256,
            ),
          ),
        );
    return row.id;
  }

  /// Finds the licence row for a verified manifest, registering it from the
  /// manifest's human-recorded terms when absent. Refuses when the licence
  /// is unknown without recorded terms, or recorded as not permitting
  /// redistribution. The importer never invents licence terms.
  Future<int> _resolveLicense(DatasetManifest manifest) async {
    final row = await (_db.select(
      _db.licenses,
    )..where((t) => t.name.equals(manifest.license))).getSingleOrNull();
    if (row != null) {
      if (!row.redistributionOk) {
        throw DatasetImportException(
          'Licence "${manifest.license}" is recorded as NOT permitting '
          'redistribution. Refusing to import.',
        );
      }
      return row.id;
    }
    if (manifest.licenseTermsSummary.trim().isEmpty) {
      throw DatasetImportException(
        'Licence "${manifest.license}" is not registered and the manifest '
        'records no licence terms. Record the licence review in '
        'docs/CONTENT_LICENSES.md first; the importer never invents one.',
      );
    }
    if (!manifest.licenseRedistributionOk) {
      throw DatasetImportException(
        'Manifest does not record license_redistribution_ok=true for '
        '"${manifest.license}". Refusing to import.',
      );
    }
    return _db
        .into(_db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: manifest.license,
            termsSummary: manifest.licenseTermsSummary,
            referenceUrl: Value(
              manifest.licenseReferenceUrl.isEmpty
                  ? null
                  : manifest.licenseReferenceUrl,
            ),
            redistributionOk: const Value(true),
          ),
        );
  }
}

/// Runs [action] and returns its result, letting list-literal companions
/// above register their assigned IDs while the list is being built.
extension<T> on T {
  T also(void Function(T) action) {
    action(this);
    return this;
  }
}
