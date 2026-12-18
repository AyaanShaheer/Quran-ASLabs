// Migration test: a v1 database file upgrades to v2 (HadeethEnc table
// created, existing data preserved, user_version bumped).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import 'package:quran_sunnah_companion/core/database/app_database.dart';

void main() {
  test('v1 file migrates to v2 keeping existing data', () async {
    final dir = await Directory.systemTemp.createTemp('migration_test');
    addTearDown(() async {
      if (dir.existsSync()) await dir.delete(recursive: true);
    });
    final path = '${dir.path}/v1.db';

    // Create a minimal v1-shaped file: user_version=1 + a sentinel table.
    final raw = sqlite3.sqlite3.open(path);
    raw.execute('CREATE TABLE keep_me (id INTEGER PRIMARY KEY, note TEXT)');
    raw.execute("INSERT INTO keep_me (note) VALUES ('preserved')");
    raw.execute('PRAGMA user_version = 1');
    raw.close();

    final db = AppDatabase.openFile(File(path));
    addTearDown(db.close);

    // Trigger migration by querying the new table.
    final entries = await db.select(db.hadeethEncEntries).get();
    expect(entries, isEmpty);

    final version = await db.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 3);

    final kept = await db.customSelect('SELECT note FROM keep_me').getSingle();
    expect(kept.read<String>('note'), 'preserved');
  });
}
