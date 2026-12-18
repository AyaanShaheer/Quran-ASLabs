import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/search_hit.dart';

/// Deterministic local search over a derived FTS5 index, with a LIKE fallback
/// where FTS5 is unavailable (see docs/DATABASE_SCHEMA.md "Indexes & search").
///
/// The index is a *copy* built from source tables ([rebuildIndex]); any
/// normalisation (unicode61 diacritic folding) lives only there. Displayed
/// text always comes from the source tables.
class SearchRepository {
  SearchRepository(this._db, {bool? fts5AvailableOverride})
    : _fts5Override = fts5AvailableOverride;

  final AppDatabase _db;
  final bool? _fts5Override;
  bool? _fts5Available;

  static const _ftsTable = 'search_fts';

  /// Probes (once) whether this SQLite build supports FTS5 virtual tables.
  Future<bool> isFts5Available() async {
    if (_fts5Override != null) return _fts5Override;
    if (_fts5Available != null) return _fts5Available!;
    try {
      await _db.customStatement(
        "CREATE VIRTUAL TABLE temp.__fts5_probe USING fts5(x)",
      );
      await _db.customStatement('DROP TABLE temp.__fts5_probe');
      _fts5Available = true;
    } catch (_) {
      _fts5Available = false;
    }
    return _fts5Available!;
  }

  /// (Re)builds the derived index from current source data.
  /// No-op returning false when FTS5 is unavailable (fallback stays correct).
  ///
  /// Implemented as single INSERT…SELECT statements in one transaction —
  /// per-row statements measured minutes-long on a slow emulator during
  /// M6 QA (25k cross-isolate round-trips), while SQL-side population is
  /// sub-second. One index row per (ayah, translation) plus one per ayah
  /// without any translation, so Arabic-only ayahs remain searchable.
  Future<bool> rebuildIndex() async {
    if (!await isFts5Available()) return false;
    await _db.transaction(() async {
      await _db.customStatement('DROP TABLE IF EXISTS $_ftsTable');
      await _db.customStatement(
        "CREATE VIRTUAL TABLE $_ftsTable USING fts5("
        "kind, reference, body, tokenize='unicode61 remove_diacritics 2')",
      );
      await _db.customStatement('''
        INSERT INTO $_ftsTable(kind, reference, body)
        SELECT 'ayah',
               s.number || ':' || a.ayah_number,
               a.arabic_text || char(10) || COALESCE(t.translation_text, '')
        FROM ayahs a
        JOIN surahs s ON s.id = a.surah_id
        LEFT JOIN translations t ON t.ayah_id = a.id
        ''');
      await _db.customStatement('''
        INSERT INTO $_ftsTable(kind, reference, body)
        SELECT 'selected',
               CAST(e.hadeeth_enc_id AS TEXT),
               e.matn_ar || char(10) || COALESCE(e.matn_en, '') || char(10) ||
                 COALESCE(e.matn_ur, '') || char(10) || e.title_ar
        FROM hadeeth_enc_entries e
        ''');
      await _db.customStatement('''
        INSERT INTO $_ftsTable(kind, reference, body)
        SELECT 'hadith',
               n.reference_number,
               COALESCE(n.arabic_text, '') || char(10) ||
                 COALESCE(t.translation_text, '')
        FROM hadith_narrations n
        LEFT JOIN hadith_translations t ON t.narration_id = n.id
        ''');
    });
    return true;
  }

  /// Searches ayahs and/or hadith. [kind] filters to 'ayah' | 'hadith';
  /// [languageCode] restricts translation matches (Arabic still matches).
  Future<List<SearchHit>> search(
    String query, {
    String? kind,
    String? languageCode,
    int limit = 50,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    if (await isFts5Available()) {
      try {
        return await _searchFts(trimmed, kind: kind, limit: limit);
      } catch (_) {
        // Index not built yet (e.g. fresh database) — fall through to LIKE.
      }
    }
    return _searchLike(
      trimmed,
      kind: kind,
      languageCode: languageCode,
      limit: limit,
    );
  }

  Future<List<SearchHit>> _searchFts(
    String query, {
    String? kind,
    String? languageCode,
    required int limit,
  }) async {
    // Quote each term: exact-phrase/AND semantics, no FTS syntax injection.
    final terms = query.split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
    if (terms.isEmpty) return const [];
    final match = terms
        .map((t) => '"${t.replaceAll('"', '""')}"')
        .join(' AND ');
    final rows = await _db
        .customSelect(
          '''
      SELECT kind, reference FROM $_ftsTable
      WHERE $_ftsTable MATCH ?
      ${kind != null ? 'AND kind = ?' : ''}
      LIMIT ?
      ''',
          variables: [
            Variable.withString(match),
            if (kind != null) Variable.withString(kind),
            Variable.withInt(limit),
          ],
        )
        .get();
    final hits = <SearchHit>[];
    for (final row in rows) {
      final hit = await _resolveHit(
        row.read<String>('kind'),
        row.read<String>('reference'),
        languageCode: languageCode,
      );
      if (hit != null) hits.add(hit);
    }
    return hits;
  }

  Future<List<SearchHit>> _searchLike(
    String query, {
    String? kind,
    String? languageCode,
    required int limit,
  }) async {
    final like = '%$query%';
    // Binds SQL NULL when languageCode is null (the `? IS NULL` arm matches).
    final langFilter = Variable<String>(languageCode);
    final hits = <SearchHit>[];

    if (kind == null || kind == 'ayah') {
      final rows = await _db
          .customSelect(
            '''
        SELECT a.id AS ayah_id, s.number AS surah_number, a.ayah_number,
               a.arabic_text, t.translation_text, t.language_code
        FROM ayahs a
        JOIN surahs s ON s.id = a.surah_id
        LEFT JOIN translations t ON t.ayah_id = a.id
        WHERE (a.arabic_text LIKE ? OR t.translation_text LIKE ?)
          AND (? IS NULL OR t.language_code IS NULL OR t.language_code = ?)
        LIMIT ?
        ''',
            variables: [
              Variable.withString(like),
              Variable.withString(like),
              langFilter,
              langFilter,
              Variable.withInt(limit),
            ],
          )
          .get();
      for (final row in rows) {
        hits.add(
          SearchHit(
            kind: 'ayah',
            reference:
                '${row.read<int>('surah_number')}:${row.read<int>('ayah_number')}',
            arabicText: row.read<String>('arabic_text'),
            translationText: row.readNullable<String>('translation_text'),
            languageCode: row.readNullable<String>('language_code'),
            surahNumber: row.read<int>('surah_number'),
            ayahNumber: row.read<int>('ayah_number'),
            ayahId: row.read<int>('ayah_id'),
          ),
        );
      }
    }

    if (kind == null || kind == 'hadith') {
      final rows = await _db
          .customSelect(
            '''
        SELECT n.id AS narration_id, n.reference_number, n.arabic_text,
               t.translation_text, t.language_code
        FROM hadith_narrations n
        LEFT JOIN hadith_translations t ON t.narration_id = n.id
        WHERE (n.arabic_text LIKE ? OR t.translation_text LIKE ?)
          AND (? IS NULL OR t.language_code IS NULL OR t.language_code = ?)
        LIMIT ?
        ''',
            variables: [
              Variable.withString(like),
              Variable.withString(like),
              langFilter,
              langFilter,
              Variable.withInt(limit),
            ],
          )
          .get();
      for (final row in rows) {
        hits.add(
          SearchHit(
            kind: 'hadith',
            reference: row.read<String>('reference_number'),
            arabicText: row.readNullable<String>('arabic_text'),
            translationText: row.readNullable<String>('translation_text'),
            languageCode: row.readNullable<String>('language_code'),
            narrationId: row.read<int>('narration_id'),
          ),
        );
      }
    }
    return hits;
  }

  /// Loads display fields from source tables for an FTS index row.
  Future<SearchHit?> _resolveHit(
    String kind,
    String reference, {
    String? languageCode,
  }) async {
    if (kind == 'selected') {
      final rows = await _db
          .customSelect(
            '''
        SELECT * FROM hadeeth_enc_entries WHERE hadeeth_enc_id = ? LIMIT 1
        ''',
            variables: [Variable.withInt(int.tryParse(reference) ?? -1)],
          )
          .get();
      if (rows.isEmpty) return null;
      final row = rows.first;
      return SearchHit(
        kind: 'selected',
        reference: 'HadeethEnc $reference',
        arabicText: row.read<String>('matn_ar'),
        translationText: languageCode == 'ur'
            ? row.readNullable<String>('matn_ur')
            : row.readNullable<String>('matn_en'),
        languageCode: languageCode,
        hadeethEncId: row.read<int>('hadeeth_enc_id'),
      );
    }
    if (kind == 'ayah') {
      final parts = reference.split(':');
      if (parts.length != 2) return null;
      final rows = await _db
          .customSelect(
            '''
        SELECT a.id AS ayah_id, s.number AS surah_number, a.ayah_number,
               a.arabic_text, t.translation_text, t.language_code
        FROM ayahs a
        JOIN surahs s ON s.id = a.surah_id
        LEFT JOIN translations t ON t.ayah_id = a.id
        WHERE s.number = ? AND a.ayah_number = ?
        LIMIT 1
        ''',
            variables: [
              Variable.withInt(int.tryParse(parts[0]) ?? -1),
              Variable.withInt(int.tryParse(parts[1]) ?? -1),
            ],
          )
          .get();
      if (rows.isEmpty) return null;
      final row = rows.first;
      return SearchHit(
        kind: 'ayah',
        reference: reference,
        arabicText: row.read<String>('arabic_text'),
        translationText: row.readNullable<String>('translation_text'),
        languageCode: row.readNullable<String>('language_code'),
        surahNumber: row.read<int>('surah_number'),
        ayahNumber: row.read<int>('ayah_number'),
        ayahId: row.read<int>('ayah_id'),
      );
    }
    final rows = await _db
        .customSelect(
          '''
      SELECT n.id AS narration_id, n.reference_number, n.arabic_text,
             t.translation_text, t.language_code
      FROM hadith_narrations n
      LEFT JOIN hadith_translations t ON t.narration_id = n.id
      WHERE n.reference_number = ?
      LIMIT 1
      ''',
          variables: [Variable.withString(reference)],
        )
        .get();
    if (rows.isEmpty) return null;
    final row = rows.first;
    return SearchHit(
      kind: 'hadith',
      reference: reference,
      arabicText: row.readNullable<String>('arabic_text'),
      translationText: row.readNullable<String>('translation_text'),
      languageCode: row.readNullable<String>('language_code'),
      narrationId: row.read<int>('narration_id'),
    );
  }
}

/// Riverpod wiring is added with the database provider in main(); this
/// repository is constructed directly by services/tests for now.
