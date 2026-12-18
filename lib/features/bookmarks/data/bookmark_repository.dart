import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// A bookmarked ayah resolved for display/navigation.
class AyahBookmarkEntry {
  const AyahBookmarkEntry({
    required this.bookmarkId,
    required this.ayahId,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameArabic,
    required this.arabicText,
    required this.createdAt,
  });

  final int bookmarkId;
  final int ayahId;
  final int surahNumber;
  final int ayahNumber;
  final String surahNameArabic;
  final String arabicText;
  final DateTime createdAt;

  String get reference => '$surahNumber:$ayahNumber';
}

/// A bookmarked HadeethEnc selected narration.
class HadeethEncBookmarkEntry {
  const HadeethEncBookmarkEntry({
    required this.bookmarkId,
    required this.hadeethEncId,
    required this.titleAr,
    required this.arabicText,
  });

  final int bookmarkId;
  final int hadeethEncId;
  final String titleAr;
  final String arabicText;
}

/// A personal note resolved to its ayah.
class AyahNoteEntry {
  const AyahNoteEntry({
    required this.ayahId,
    required this.note,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameArabic,
  });

  final int ayahId;
  final String note;
  final int surahNumber;
  final int ayahNumber;
  final String surahNameArabic;

  String get reference => '$surahNumber:$ayahNumber';
}

/// A bookmarked narration resolved for display/navigation.
class HadithBookmarkEntry {
  const HadithBookmarkEntry({
    required this.bookmarkId,
    required this.narrationId,
    required this.collectionName,
    required this.referenceNumber,
    required this.arabicText,
  });

  final int bookmarkId;
  final int narrationId;
  final String collectionName;
  final String referenceNumber;
  final String arabicText;

  String get reference => '$collectionName $referenceNumber';
}

/// Local bookmarks and personal notes. Everything stays on-device.
class BookmarkRepository {
  BookmarkRepository(this._db);

  final AppDatabase _db;

  static const _ayahType = 'ayah';
  static const _hadithType = 'hadith';
  static const _hadeethEncType = 'hadeethenc';
  static const _noteAyahType = 'ayah';

  // --- Bookmarks -----------------------------------------------------------

  Stream<Set<int>> watchBookmarkedAyahIds() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_ayahType));
    return query.watch().map((rows) => rows.map((r) => r.contentId).toSet());
  }

  Stream<int> watchAyahBookmarkCount() =>
      watchBookmarkedAyahIds().map((ids) => ids.length);

  Stream<List<AyahBookmarkEntry>> watchAyahBookmarks() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_ayahType))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().asyncMap((rows) async {
      final entries = <AyahBookmarkEntry>[];
      for (final row in rows) {
        final entry = await _resolveAyahBookmark(row);
        if (entry != null) entries.add(entry);
      }
      return entries;
    });
  }

  Future<bool> isAyahBookmarked(int ayahId) async {
    final row =
        await (_db.select(_db.bookmarks)..where(
              (t) =>
                  t.contentType.equals(_ayahType) & t.contentId.equals(ayahId),
            ))
            .getSingleOrNull();
    return row != null;
  }

  /// Toggles an ayah bookmark. Returns the new bookmarked state.
  Future<bool> toggleAyahBookmark(int ayahId) async {
    final existing =
        await (_db.select(_db.bookmarks)..where(
              (t) =>
                  t.contentType.equals(_ayahType) & t.contentId.equals(ayahId),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(
        _db.bookmarks,
      )..where((t) => t.id.equals(existing.id))).go();
      return false;
    }
    await _db
        .into(_db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            contentType: _ayahType,
            contentId: ayahId,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    return true;
  }

  Future<void> removeBookmark(int bookmarkId) async {
    await (_db.delete(
      _db.bookmarks,
    )..where((t) => t.id.equals(bookmarkId))).go();
  }

  Future<AyahBookmarkEntry?> _resolveAyahBookmark(Bookmark row) async {
    final ayah = await (_db.select(
      _db.ayahs,
    )..where((t) => t.id.equals(row.contentId))).getSingleOrNull();
    if (ayah == null) return null;
    final surah = await (_db.select(
      _db.surahs,
    )..where((t) => t.id.equals(ayah.surahId))).getSingleOrNull();
    if (surah == null) return null;
    return AyahBookmarkEntry(
      bookmarkId: row.id,
      ayahId: row.contentId,
      surahNumber: surah.number,
      ayahNumber: ayah.ayahNumber,
      surahNameArabic: surah.nameArabic,
      arabicText: ayah.arabicText,
      createdAt: row.createdAt,
    );
  }

  // --- HadeethEnc selected-narration bookmarks -------------------------

  Stream<Set<int>> watchBookmarkedHadeethEncIds() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_hadeethEncType));
    return query.watch().map((rows) => rows.map((r) => r.contentId).toSet());
  }

  Stream<List<HadeethEncBookmarkEntry>> watchHadeethEncBookmarks() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_hadeethEncType))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().asyncMap((rows) async {
      final entries = <HadeethEncBookmarkEntry>[];
      for (final row in rows) {
        final entry = await _db
            .customSelect(
              'SELECT * FROM hadeeth_enc_entries WHERE hadeeth_enc_id = ?',
              variables: [Variable.withInt(row.contentId)],
            )
            .getSingleOrNull();
        if (entry == null) continue;
        entries.add(
          HadeethEncBookmarkEntry(
            bookmarkId: row.id,
            hadeethEncId: entry.read<int>('hadeeth_enc_id'),
            titleAr: entry.read<String>('title_ar'),
            arabicText: entry.read<String>('matn_ar'),
          ),
        );
      }
      return entries;
    });
  }

  Future<bool> toggleHadeethEncBookmark(int entryRowId) =>
      _toggleBookmark(_hadeethEncType, entryRowId);

  // --- Personal notes (local only, never generated) ------------------------

  Stream<Map<int, String>> watchAyahNotes() {
    final query = _db.select(_db.personalNotes)
      ..where((t) => t.contentType.equals(_noteAyahType));
    return query.watch().map(
      (rows) => {for (final r in rows) r.contentId: r.note},
    );
  }

  Future<String?> getAyahNote(int ayahId) async {
    final row =
        await (_db.select(_db.personalNotes)..where(
              (t) =>
                  t.contentType.equals(_noteAyahType) &
                  t.contentId.equals(ayahId),
            ))
            .getSingleOrNull();
    return row?.note;
  }

  /// Saves (or, when [note] is blank, deletes) the note for an ayah.
  Future<void> saveAyahNote(int ayahId, String note) async {
    final trimmed = note.trim();
    final existing =
        await (_db.select(_db.personalNotes)..where(
              (t) =>
                  t.contentType.equals(_noteAyahType) &
                  t.contentId.equals(ayahId),
            ))
            .getSingleOrNull();
    if (trimmed.isEmpty) {
      if (existing != null) {
        await (_db.delete(
          _db.personalNotes,
        )..where((t) => t.id.equals(existing.id))).go();
      }
      return;
    }
    final now = DateTime.now().toUtc();
    if (existing == null) {
      await _db
          .into(_db.personalNotes)
          .insert(
            PersonalNotesCompanion.insert(
              contentType: _noteAyahType,
              contentId: ayahId,
              note: trimmed,
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (_db.update(
        _db.personalNotes,
      )..where((t) => t.id.equals(existing.id))).write(
        PersonalNotesCompanion(note: Value(trimmed), updatedAt: Value(now)),
      );
    }
  }

  /// All ayah notes resolved with their ayah reference, newest first.
  Stream<List<AyahNoteEntry>> watchAyahNoteEntries() {
    final query = _db.select(_db.personalNotes)
      ..where((t) => t.contentType.equals(_noteAyahType))
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return query.watch().asyncMap((rows) async {
      final entries = <AyahNoteEntry>[];
      for (final row in rows) {
        final ayah = await (_db.select(
          _db.ayahs,
        )..where((t) => t.id.equals(row.contentId))).getSingleOrNull();
        if (ayah == null) continue;
        final surah = await (_db.select(
          _db.surahs,
        )..where((t) => t.id.equals(ayah.surahId))).getSingleOrNull();
        if (surah == null) continue;
        entries.add(
          AyahNoteEntry(
            ayahId: row.contentId,
            note: row.note,
            surahNumber: surah.number,
            ayahNumber: ayah.ayahNumber,
            surahNameArabic: surah.nameArabic,
          ),
        );
      }
      return entries;
    });
  }

  // --- Hadith bookmarks ------------------------------------------------------

  Stream<Set<int>> watchBookmarkedHadithIds() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_hadithType));
    return query.watch().map((rows) => rows.map((r) => r.contentId).toSet());
  }

  Stream<List<HadithBookmarkEntry>> watchHadithBookmarks() {
    final query = _db.select(_db.bookmarks)
      ..where((t) => t.contentType.equals(_hadithType))
      ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]);
    return query.watch().asyncMap((rows) async {
      final entries = <HadithBookmarkEntry>[];
      for (final row in rows) {
        final entry = await _resolveHadithBookmark(row);
        if (entry != null) entries.add(entry);
      }
      return entries;
    });
  }

  /// Toggles a hadith bookmark. Returns the new bookmarked state.
  Future<bool> toggleHadithBookmark(int narrationId) =>
      _toggleBookmark(_hadithType, narrationId);

  Future<HadithBookmarkEntry?> _resolveHadithBookmark(Bookmark row) async {
    final narration = await (_db.select(
      _db.hadithNarrations,
    )..where((t) => t.id.equals(row.contentId))).getSingleOrNull();
    if (narration == null) return null;
    final collection = await (_db.select(
      _db.hadithCollections,
    )..where((t) => t.id.equals(narration.collectionId))).getSingleOrNull();
    if (collection == null) return null;
    return HadithBookmarkEntry(
      bookmarkId: row.id,
      narrationId: row.contentId,
      collectionName: collection.name,
      referenceNumber: narration.referenceNumber,
      arabicText: narration.arabicText ?? '',
    );
  }

  Future<bool> _toggleBookmark(String contentType, int contentId) async {
    final existing =
        await (_db.select(_db.bookmarks)..where(
              (t) =>
                  t.contentType.equals(contentType) &
                  t.contentId.equals(contentId),
            ))
            .getSingleOrNull();
    if (existing != null) {
      await (_db.delete(
        _db.bookmarks,
      )..where((t) => t.id.equals(existing.id))).go();
      return false;
    }
    await _db
        .into(_db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            contentType: contentType,
            contentId: contentId,
            createdAt: DateTime.now().toUtc(),
          ),
        );
    return true;
  }
}
