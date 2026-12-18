import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart' as db;
import '../domain/hadeethenc_entry.dart';

/// Read access to verbatim HadeethEnc selected narrations.
class HadeethEncRepository {
  HadeethEncRepository(this._db);

  final db.AppDatabase _db;

  Future<int> count() async {
    final row = await _db
        .customSelect('SELECT COUNT(*) AS c FROM hadeeth_enc_entries')
        .getSingle();
    return row.read<int>('c');
  }

  /// Deterministic Hadith of the Day: one entry per calendar day, cycling
  /// through the whole corpus (stable across devices for the same date).
  Future<HadeethEncEntry?> dailyEntry(DateTime date) async {
    final total = await count();
    if (total == 0) return null;
    final epochDay =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final offset = epochDay % total;
    final rows =
        await (_db.select(_db.hadeethEncEntries)
              ..orderBy([(t) => OrderingTerm.asc(t.hadeethEncId)])
              ..limit(1, offset: offset))
            .get();
    return rows.isEmpty ? null : _toEntry(rows.single);
  }

  Future<HadeethEncEntry?> byHadeethEncId(int hadeethEncId) async {
    final row = await (_db.select(
      _db.hadeethEncEntries,
    )..where((t) => t.hadeethEncId.equals(hadeethEncId))).getSingleOrNull();
    return row == null ? null : _toEntry(row);
  }

  Future<List<HadeethEncEntry>> page({
    required int offset,
    required int limit,
  }) async {
    final rows =
        await (_db.select(_db.hadeethEncEntries)
              ..orderBy([(t) => OrderingTerm.asc(t.hadeethEncId)])
              ..limit(limit, offset: offset))
            .get();
    return rows.map(_toEntry).toList();
  }

  Future<List<HadeethEncEntry>> search(String query, {int limit = 100}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final like = '%$trimmed%';
    final rows = await _db
        .customSelect(
          '''
          SELECT * FROM hadeeth_enc_entries
          WHERE matn_ar LIKE ? OR matn_en LIKE ? OR matn_ur LIKE ?
             OR title_en LIKE ? OR title_ur LIKE ? OR title_ar LIKE ?
          ORDER BY hadeeth_enc_id LIMIT ?
          ''',
          variables: [
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
            Variable.withInt(limit),
          ],
        )
        .get();
    return rows.map(_entryFromRow).toList();
  }

  /// Edition/attribution string of the seeded HadeethEnc source, for the
  /// on-screen credit line (version information kept with the content).
  Future<String?> sourceAttribution() async {
    final row = await _db
        .customSelect(
          "SELECT edition FROM sources WHERE name LIKE 'HadeethEnc%' "
          'ORDER BY id DESC LIMIT 1',
        )
        .getSingleOrNull();
    return row?.readNullable<String>('edition');
  }

  HadeethEncEntry _toEntry(db.HadeethEncEntry row) => HadeethEncEntry(
    hadeethEncId: row.hadeethEncId,
    titleAr: row.titleAr,
    titleEn: row.titleEn,
    titleUr: row.titleUr,
    matnAr: row.matnAr,
    matnEn: row.matnEn,
    matnUr: row.matnUr,
    explanationAr: row.explanationAr,
    explanationEn: row.explanationEn,
    explanationUr: row.explanationUr,
    benefitsAr: row.benefitsAr,
    benefitsEn: row.benefitsEn,
    benefitsUr: row.benefitsUr,
    gradeAr: row.gradeAr,
    gradeEn: row.gradeEn,
    gradeUr: row.gradeUr,
    takhrijAr: row.takhrijAr,
    takhrijEn: row.takhrijEn,
    takhrijUr: row.takhrijUr,
    link: row.link,
    rowId: row.id,
  );

  HadeethEncEntry _entryFromRow(QueryRow row) => HadeethEncEntry(
    hadeethEncId: row.read<int>('hadeeth_enc_id'),
    titleAr: row.read<String>('title_ar'),
    titleEn: row.readNullable<String>('title_en'),
    titleUr: row.readNullable<String>('title_ur'),
    matnAr: row.read<String>('matn_ar'),
    matnEn: row.readNullable<String>('matn_en'),
    matnUr: row.readNullable<String>('matn_ur'),
    explanationAr: row.readNullable<String>('explanation_ar'),
    explanationEn: row.readNullable<String>('explanation_en'),
    explanationUr: row.readNullable<String>('explanation_ur'),
    benefitsAr: row.readNullable<String>('benefits_ar'),
    benefitsEn: row.readNullable<String>('benefits_en'),
    benefitsUr: row.readNullable<String>('benefits_ur'),
    gradeAr: row.readNullable<String>('grade_ar'),
    gradeEn: row.readNullable<String>('grade_en'),
    gradeUr: row.readNullable<String>('grade_ur'),
    takhrijAr: row.readNullable<String>('takhrij_ar'),
    takhrijEn: row.readNullable<String>('takhrij_en'),
    takhrijUr: row.readNullable<String>('takhrij_ur'),
    link: row.readNullable<String>('link'),
  );
}
