import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/hadith_models.dart';

/// Read access to the locally seeded Hadith collections.
class HadithRepository {
  HadithRepository(this._db);

  final AppDatabase _db;

  Stream<List<HadithCollectionSummary>> watchCollections() {
    return _db.select(_db.hadithCollections).watch().asyncMap((rows) async {
      final summaries = <HadithCollectionSummary>[];
      for (final row in rows) {
        summaries.add(
          HadithCollectionSummary(
            id: row.id,
            name: row.name,
            originalName: row.originalName,
            edition: row.edition,
            narrationCount: await _countNarrations(row.id),
          ),
        );
      }
      return summaries;
    });
  }

  Future<int> _countNarrations(int collectionId) async {
    final countRow = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM hadith_narrations '
          'WHERE collection_id = ?',
          variables: [Variable.withInt(collectionId)],
        )
        .getSingle();
    return countRow.read<int>('c');
  }

  Future<HadithCollectionSummary?> getCollection(int id) async {
    final row = await (_db.select(
      _db.hadithCollections,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return HadithCollectionSummary(
      id: row.id,
      name: row.name,
      originalName: row.originalName,
      edition: row.edition,
      narrationCount: await _countNarrations(row.id),
    );
  }

  /// One page of narrations in source order (flat sequence; the current
  /// source provides no book/chapter structure).
  Future<List<HadithNarrationEntry>> narrationsPage(
    int collectionId, {
    required int offset,
    required int limit,
  }) async {
    final collectionName = await _collectionName(collectionId);
    final rows =
        await (_db.select(_db.hadithNarrations)
              ..where((t) => t.collectionId.equals(collectionId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(limit, offset: offset))
            .get();
    return _toEntries(rows, collectionName);
  }

  /// Substring search within one collection (Arabic text). The global
  /// search page uses the FTS index for diacritic-insensitive matching;
  /// this is the simple in-collection filter.
  Future<List<HadithNarrationEntry>> searchInCollection(
    int collectionId,
    String query, {
    int limit = 100,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final collectionName = await _collectionName(collectionId);
    final rows = await _db
        .customSelect(
          'SELECT * FROM hadith_narrations WHERE collection_id = ? '
          'AND arabic_text LIKE ? ORDER BY id LIMIT ?',
          variables: [
            Variable.withInt(collectionId),
            Variable.withString('%$trimmed%'),
            Variable.withInt(limit),
          ],
        )
        .get();
    return _toEntries(rows.map(_rowFromSelect).toList(), collectionName);
  }

  Future<HadithNarrationDetail?> getNarrationDetail(int narrationId) async {
    final row = await (_db.select(
      _db.hadithNarrations,
    )..where((t) => t.id.equals(narrationId))).getSingleOrNull();
    if (row == null) return null;
    final collectionName = await _collectionName(row.collectionId);
    final entries = await _toEntries([row], collectionName);
    final gradings = await (_db.select(
      _db.hadithGradings,
    )..where((t) => t.narrationId.equals(narrationId))).get();
    return HadithNarrationDetail(
      entry: entries.single,
      gradings: [
        for (final g in gradings)
          HadithGradingEntry(
            grading: g.grading,
            scholar: g.scholar,
            gradingSource: g.gradingSource,
            edition: g.edition,
            notes: g.notes,
          ),
      ],
    );
  }

  Future<String> _collectionName(int collectionId) async {
    final row = await (_db.select(
      _db.hadithCollections,
    )..where((t) => t.id.equals(collectionId))).getSingleOrNull();
    return row?.name ?? '';
  }

  Future<List<HadithNarrationEntry>> _toEntries(
    List<HadithNarration> rows,
    String collectionName,
  ) async {
    if (rows.isEmpty) return const [];
    final translations = await (_db.select(
      _db.hadithTranslations,
    )..where((t) => t.narrationId.isIn(rows.map((r) => r.id).toList()))).get();
    final byNarration = <int, Map<String, String>>{};
    final translators = <int, Map<String, String>>{};
    for (final tr in translations) {
      byNarration.putIfAbsent(tr.narrationId, () => {})[tr.languageCode] =
          tr.translationText;
      translators.putIfAbsent(tr.narrationId, () => {})[tr.languageCode] =
          tr.translator;
    }
    return [
      for (final row in rows)
        HadithNarrationEntry(
          id: row.id,
          collectionId: row.collectionId,
          collectionName: collectionName,
          referenceNumber: row.referenceNumber,
          numberingScheme: row.numberingScheme,
          arabicText: row.arabicText ?? '',
          edition: row.edition,
          translationsByLanguage: byNarration[row.id] ?? const {},
          translatorsByLanguage: translators[row.id] ?? const {},
        ),
    ];
  }

  HadithNarration _rowFromSelect(QueryRow row) {
    return HadithNarration(
      id: row.read<int>('id'),
      collectionId: row.read<int>('collection_id'),
      // Selected via raw SQL for search; book/chapter not needed for lists.
      bookId: row.readNullable<int>('book_id'),
      chapterId: row.readNullable<int>('chapter_id'),
      sourceId: row.read<int>('source_id'),
      referenceNumber: row.read<String>('reference_number'),
      numberingScheme: row.read<String>('numbering_scheme'),
      edition: row.readNullable<String>('edition'),
      arabicText: row.readNullable<String>('arabic_text'),
    );
  }
}
