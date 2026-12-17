import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// One reading-progress row resolved with its surah number/name.
class ProgressEntry {
  const ProgressEntry({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.ayahNumber,
    required this.lastReadAt,
    required this.explicitlyMarkedRead,
  });

  final int surahNumber;
  final String surahNameArabic;
  final int ayahNumber;
  final DateTime lastReadAt;
  final bool explicitlyMarkedRead;

  String get reference => '$surahNumber:$ayahNumber';
}

/// Reading progress derived strictly from explicit local records:
/// opening an ayah updates `lastReadAt` (for Continue Reading / recents)
/// but NEVER sets `explicitlyMarkedRead` — only the reader's explicit
/// "Mark as read" action does.
class ReadingProgressRepository {
  ReadingProgressRepository(this._db);

  final AppDatabase _db;

  Future<int?> _surahIdForNumber(int surahNumber) async {
    final row = await (_db.select(
      _db.surahs,
    )..where((t) => t.number.equals(surahNumber))).getSingleOrNull();
    return row?.id;
  }

  Future<ReadingProgressData?> _rowFor(int surahId, int ayahNumber) async {
    return (_db.select(_db.readingProgress)..where(
          (t) => t.surahId.equals(surahId) & t.ayahNumber.equals(ayahNumber),
        ))
        .getSingleOrNull();
  }

  /// Records that the reader opened [surahNumber]:[ayahNumber] now.
  /// Preserves any existing explicit mark.
  Future<void> recordOpened(int surahNumber, int ayahNumber) async {
    final surahId = await _surahIdForNumber(surahNumber);
    if (surahId == null) return;
    final now = DateTime.now().toUtc();
    final existing = await _rowFor(surahId, ayahNumber);
    if (existing == null) {
      await _db
          .into(_db.readingProgress)
          .insert(
            ReadingProgressCompanion.insert(
              surahId: surahId,
              ayahNumber: ayahNumber,
              lastReadAt: now,
            ),
          );
    } else {
      await (_db.update(_db.readingProgress)
            ..where((t) => t.id.equals(existing.id)))
          .write(ReadingProgressCompanion(lastReadAt: Value(now)));
    }
  }

  /// Explicit user action: mark/unmark an ayah as read.
  Future<void> setExplicitlyMarked(
    int surahNumber,
    int ayahNumber,
    bool marked,
  ) async {
    final surahId = await _surahIdForNumber(surahNumber);
    if (surahId == null) return;
    final now = DateTime.now().toUtc();
    final existing = await _rowFor(surahId, ayahNumber);
    if (existing == null) {
      await _db
          .into(_db.readingProgress)
          .insert(
            ReadingProgressCompanion.insert(
              surahId: surahId,
              ayahNumber: ayahNumber,
              lastReadAt: now,
              explicitlyMarkedRead: Value(marked),
            ),
          );
    } else {
      await (_db.update(
        _db.readingProgress,
      )..where((t) => t.id.equals(existing.id))).write(
        ReadingProgressCompanion(
          lastReadAt: Value(now),
          explicitlyMarkedRead: Value(marked),
        ),
      );
    }
  }

  Stream<int> watchMarkedReadCount() {
    final query = _db.select(_db.readingProgress)
      ..where((t) => t.explicitlyMarkedRead.equals(true));
    return query.watch().map((rows) => rows.length);
  }

  /// Explicitly-marked ayahs whose last activity is today (local date),
  /// for the daily-goal progress bar.
  Stream<int> watchMarkedReadTodayCount() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toUtc();
    final query = _db.select(_db.readingProgress)
      ..where(
        (t) =>
            t.explicitlyMarkedRead.equals(true) &
            t.lastReadAt.isBiggerOrEqualValue(startOfDay),
      );
    return query.watch().map((rows) => rows.length);
  }

  Stream<Set<int>> watchMarkedAyahNumbers(int surahNumber) async* {
    final surahId = await _surahIdForNumber(surahNumber);
    if (surahId == null) {
      yield const <int>{};
      return;
    }
    final query = _db.select(_db.readingProgress)
      ..where(
        (t) => t.surahId.equals(surahId) & t.explicitlyMarkedRead.equals(true),
      );
    yield* query.watch().map((rows) => rows.map((r) => r.ayahNumber).toSet());
  }

  Stream<ProgressEntry?> watchLastOpened() {
    final query = _db.select(_db.readingProgress)
      ..orderBy([(t) => OrderingTerm.desc(t.lastReadAt)])
      ..limit(1);
    return query.watch().asyncMap((rows) async {
      if (rows.isEmpty) return null;
      return _resolve(rows.first);
    });
  }

  Stream<List<ProgressEntry>> watchRecent(int limit) {
    final query = _db.select(_db.readingProgress)
      ..orderBy([(t) => OrderingTerm.desc(t.lastReadAt)])
      ..limit(limit);
    return query.watch().asyncMap((rows) async {
      final entries = <ProgressEntry>[];
      for (final row in rows) {
        final entry = await _resolve(row);
        if (entry != null) entries.add(entry);
      }
      return entries;
    });
  }

  Future<ProgressEntry?> _resolve(ReadingProgressData row) async {
    final surah = await (_db.select(
      _db.surahs,
    )..where((t) => t.id.equals(row.surahId))).getSingleOrNull();
    if (surah == null) return null;
    return ProgressEntry(
      surahNumber: surah.number,
      surahNameArabic: surah.nameArabic,
      ayahNumber: row.ayahNumber,
      lastReadAt: row.lastReadAt,
      explicitlyMarkedRead: row.explicitlyMarkedRead,
    );
  }
}
