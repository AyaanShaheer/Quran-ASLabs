// Database tests: schema creation, version, FK enforcement, uniqueness.
// All rows are synthetic structural fixtures (see fixtures.dart).

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:quran_sunnah_companion/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.memory();
  });
  tearDown(() async {
    await db.close();
  });

  Future<int> seedLicenseAndSource() async {
    final licenseId = await db
        .into(db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: 'Fixture Licence v1',
            termsSummary: 'fixture terms',
            redistributionOk: const Value(true),
          ),
        );
    final sourceId = await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            name: 'Fixture Source (synthetic)',
            datasetVersion: 'fixture-1',
            language: 'en',
            licenseId: licenseId,
            attribution: 'fixture attribution',
          ),
        );
    return sourceId;
  }

  test('v1 schema creates all tables and sets user_version=1', () async {
    final versionRows = await db
        .customSelect('PRAGMA user_version')
        .getSingle();
    expect(versionRows.read<int>('user_version'), 2);

    final fkRows = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fkRows.read<int>('foreign_keys'), 1);

    final tables = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
        .get();
    final names = tables.map((r) => r.read<String>('name')).toSet();
    for (final expected in [
      'licenses',
      'sources',
      'surahs',
      'ayahs',
      'translations',
      'hadith_collections',
      'hadith_books',
      'hadith_chapters',
      'hadith_narrations',
      'hadith_translations',
      'hadith_gradings',
      'bookmarks',
      'reading_progress',
      'personal_notes',
      'reading_sessions',
      'app_settings_entries',
      'hadeeth_enc_entries',
    ]) {
      expect(names, contains(expected), reason: 'missing table $expected');
    }
    expect(db.schemaVersion, 2);
  });

  test('foreign keys are enforced (ayah with unknown surah fails)', () async {
    final sourceId = await seedLicenseAndSource();
    await expectLater(
      db
          .into(db.ayahs)
          .insert(
            AyahsCompanion.insert(
              surahId: 999,
              sourceId: sourceId,
              ayahNumber: 1,
              arabicText: 'fixture text',
              datasetVersion: 'fixture-1',
            ),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('unique (source, surah, ayah) rejects duplicates', () async {
    final sourceId = await seedLicenseAndSource();
    final surahId = await db
        .into(db.surahs)
        .insert(
          SurahsCompanion.insert(
            sourceId: sourceId,
            number: 1,
            nameArabic: 'FixtureSurah',
            ayahCount: 3,
          ),
        );
    AyahsCompanion ayah() => AyahsCompanion.insert(
      surahId: surahId,
      sourceId: sourceId,
      ayahNumber: 1,
      arabicText: 'fixture text',
      datasetVersion: 'fixture-1',
    );
    await db.into(db.ayahs).insert(ayah());
    await expectLater(
      db.into(db.ayahs).insert(ayah()),
      throwsA(isA<Exception>()),
    );
  });

  test('unique source (name, version) rejects re-import seed', () async {
    await seedLicenseAndSource();
    await expectLater(seedLicenseAndSource(), throwsA(isA<Exception>()));
  });

  test('bookmarks and settings entries enforce their unique keys', () async {
    await db
        .into(db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            contentType: 'ayah',
            contentId: 7,
            createdAt: DateTime.utc(2026),
          ),
        );
    await expectLater(
      db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              contentType: 'ayah',
              contentId: 7,
              createdAt: DateTime.utc(2026),
            ),
          ),
      throwsA(isA<Exception>()),
    );

    await db
        .into(db.appSettingsEntries)
        .insert(
          AppSettingsEntriesCompanion.insert(settingsKey: 'k', value: 'v'),
        );
    await expectLater(
      db
          .into(db.appSettingsEntries)
          .insert(
            AppSettingsEntriesCompanion.insert(settingsKey: 'k', value: 'v2'),
          ),
      throwsA(isA<Exception>()),
    );
  });

  test('offline CRUD round-trip for notes and progress', () async {
    final sourceId = await seedLicenseAndSource();
    final surahId = await db
        .into(db.surahs)
        .insert(
          SurahsCompanion.insert(
            sourceId: sourceId,
            number: 1,
            nameArabic: 'FixtureSurah',
            ayahCount: 3,
          ),
        );
    await db
        .into(db.readingProgress)
        .insert(
          ReadingProgressCompanion.insert(
            surahId: surahId,
            ayahNumber: 2,
            lastReadAt: DateTime.utc(2026, 1, 2),
            explicitlyMarkedRead: const Value(true),
          ),
        );
    await db
        .into(db.personalNotes)
        .insert(
          PersonalNotesCompanion.insert(
            contentType: 'ayah',
            contentId: 42,
            note: 'fixture note',
            createdAt: DateTime.utc(2026),
            updatedAt: DateTime.utc(2026),
          ),
        );

    final progress = await db.select(db.readingProgress).getSingle();
    expect(progress.explicitlyMarkedRead, isTrue);
    final notes = await db.select(db.personalNotes).get();
    expect(notes.single.note, 'fixture note');
  });
}
