import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import 'tables.dart';

part 'app_database.g.dart';

/// Local SQLite database (Drift). Schema: docs/DATABASE_SCHEMA.md.
///
/// Migrations are versioned by [schemaVersion]; add upgrade steps in
/// [MigrationStrategy.onUpgrade] one version at a time and cover each with a
/// migration test. Foreign keys are always ON (pragma set in setup and in
/// beforeOpen, since the migrator toggles them during upgrades).
@DriftDatabase(
  tables: [
    Licenses,
    Sources,
    Surahs,
    Ayahs,
    Translations,
    HadithCollections,
    HadithBooks,
    HadithChapters,
    HadithNarrations,
    HadithTranslations,
    HadithGradings,
    Bookmarks,
    ReadingProgress,
    PersonalNotes,
    ReadingSessions,
    AppSettingsEntries,
    HadeethEncEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// In-memory database for tests.
  factory AppDatabase.memory() =>
      AppDatabase(NativeDatabase.memory(setup: _enableForeignKeys));

  /// File-backed database running on a background isolate (app runtime).
  factory AppDatabase.openFile(File file) => AppDatabase(
    NativeDatabase.createInBackground(file, setup: _enableForeignKeys),
  );

  static void _enableForeignKeys(sqlite3.Database db) {
    db.execute('PRAGMA foreign_keys = ON');
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // v2 (Milestone 8): HadeethEnc selected-narrations table.
        await m.createTable(hadeethEncEntries);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
