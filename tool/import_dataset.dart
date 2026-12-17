import 'dart:io';

import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';

import '_dataset_io.dart';

/// Usage: dart run tool/import_dataset.dart `<dataset_dir>` `<db_path>`
///
/// Imports quran.json/hadith.json (whichever exist) into the Drift database
/// at `<db_path>`, transactionally. Refuses unverified manifests, invalid
/// datasets, unregistered licences and duplicate source+version imports —
/// see DatasetImporter. Exit 1 on any refusal; the DB is left untouched.
Future<void> main(List<String> args) async {
  if (args.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/import_dataset.dart `<dataset_dir>` `<db_path>`',
    );
    exitCode = 2;
    return;
  }
  final LoadedDataset loaded;
  try {
    loaded = await loadDataset(Directory(args.first));
  } on FormatException catch (e) {
    stderr.writeln('Cannot load dataset: ${e.message}');
    exitCode = 2;
    return;
  }

  // One directory = one source dataset (one manifest). Quran and Hadith
  // datasets come from different sources, so they are imported separately.
  if (loaded.quran != null && loaded.hadith != null) {
    stderr.writeln(
      'Dataset directory contains both quran.json and hadith.json. '
      'Split them into separate single-source directories and import each.',
    );
    exitCode = 2;
    return;
  }

  final db = AppDatabase.openFile(File(args[1]));
  try {
    final importer = DatasetImporter(db);
    if (loaded.quran != null) {
      final result = await importer.importQuran(
        loaded.manifest,
        loaded.quran!,
        actualChecksumSha256: loaded.combinedChecksum,
      );
      stdout.writeln(
        'Imported Quran: source #${result.sourceId} '
        '${result.recordCounts}',
      );
    }
    if (loaded.hadith != null) {
      final result = await importer.importHadith(
        loaded.manifest,
        loaded.hadith!,
        actualChecksumSha256: loaded.combinedChecksum,
      );
      stdout.writeln(
        'Imported Hadith: source #${result.sourceId} '
        '${result.recordCounts}',
      );
    }
  } on DatasetImportException catch (e) {
    stderr.writeln('IMPORT REFUSED:\n$e');
    exitCode = 1;
  } finally {
    await db.close();
  }
}
