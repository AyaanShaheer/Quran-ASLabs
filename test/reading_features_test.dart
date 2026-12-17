// Reading-feature behaviour tests against a fixture-seeded in-memory DB:
// explicit-mark semantics, last-opened, bookmarks, notes.
// All seeded text is synthetic (see fixtures.dart).

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/features/bookmarks/data/bookmark_repository.dart';
import 'package:quran_sunnah_companion/features/quran/data/quran_repository.dart';
import 'package:quran_sunnah_companion/features/reading_progress/data/reading_progress_repository.dart';

import 'fixtures.dart';

void main() {
  late AppDatabase db;
  late QuranRepository quran;
  late ReadingProgressRepository progress;
  late BookmarkRepository bookmarks;

  setUp(() async {
    db = AppDatabase.memory();
    await db
        .into(db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: 'Fixture Licence v1',
            termsSummary: 'fixture terms',
            redistributionOk: const Value(true),
          ),
        );
    await DatasetImporter(db)
        .importQuran(fixtureManifest(), validQuranFixture());
    quran = QuranRepository(db);
    progress = ReadingProgressRepository(db);
    bookmarks = BookmarkRepository(db);
  });
  tearDown(() async {
    await db.close();
  });

  test('opening an ayah records position but does NOT mark it read', () async {
    await progress.recordOpened(1, 2);
    expect(await progress.watchMarkedReadCount().first, 0);
    final last = await progress.watchLastOpened().first;
    expect(last?.reference, '1:2');
    expect(last?.explicitlyMarkedRead, isFalse);
  });

  test('explicit mark counts; re-opening preserves the mark', () async {
    await progress.setExplicitlyMarked(1, 2, true);
    expect(await progress.watchMarkedReadCount().first, 1);
    expect(await progress.watchMarkedAyahNumbers(1).first, {2});

    // Drift dateTime columns store whole seconds; space the writes so the
    // later opening is unambiguously the most recent (as in real usage).
    await Future<void>.delayed(const Duration(seconds: 1));
    await progress.recordOpened(1, 3);
    expect(await progress.watchMarkedAyahNumbers(1).first, {2});
    final last = await progress.watchLastOpened().first;
    expect(last?.reference, '1:3');

    await progress.setExplicitlyMarked(1, 2, false);
    expect(await progress.watchMarkedReadCount().first, 0);
  });

  test('bookmark toggle persists and resolves reference', () async {
    final detail = await quran.getSurahDetail(2);
    final ayahId = detail!.ayahs.first.id;

    expect(await bookmarks.toggleAyahBookmark(ayahId), isTrue);
    expect(await bookmarks.watchBookmarkedAyahIds().first, {ayahId});
    final entries = await bookmarks.watchAyahBookmarks().first;
    expect(entries.single.reference, '2:1');

    expect(await bookmarks.toggleAyahBookmark(ayahId), isFalse);
    expect(await bookmarks.watchBookmarkedAyahIds().first, isEmpty);
  });

  test('notes save, list resolved, and blank deletes', () async {
    final detail = await quran.getSurahDetail(1);
    final ayahId = detail!.ayahs[1].id;

    await bookmarks.saveAyahNote(ayahId, 'fixture personal note');
    expect(await bookmarks.getAyahNote(ayahId), 'fixture personal note');
    final entries = await bookmarks.watchAyahNoteEntries().first;
    expect(entries.single.reference, '1:2');
    expect(entries.single.note, 'fixture personal note');

    await bookmarks.saveAyahNote(ayahId, '   ');
    expect(await bookmarks.getAyahNote(ayahId), isNull);
    expect(await bookmarks.watchAyahNoteEntries().first, isEmpty);
  });
}
