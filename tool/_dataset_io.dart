import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'package:quran_sunnah_companion/core/content/dataset_models.dart';

/// Shared dataset-directory reading for the tool CLIs.
///
/// A dataset directory contains `manifest.json` plus `quran.json` and/or
/// `hadith.json`. Combined checksum (compared against the manifest when
/// present) is defined as SHA-256 over the concatenated bytes of the data
/// files in the order quran.json, hadith.json (missing files skipped).
class LoadedDataset {
  const LoadedDataset({
    required this.manifest,
    required this.quran,
    required this.hadith,
    required this.combinedChecksum,
  });

  final DatasetManifest manifest;
  final QuranDatasetFile? quran;
  final HadithDatasetFile? hadith;
  final String combinedChecksum;
}

Future<LoadedDataset> loadDataset(Directory dir) async {
  final manifestFile = File('${dir.path}/manifest.json');
  if (!manifestFile.existsSync()) {
    throw FormatException('No manifest.json in ${dir.path}');
  }
  final manifest = DatasetManifest.fromJson(
    jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>,
  );

  final digest = _Checksum();
  QuranDatasetFile? quran;
  HadithDatasetFile? hadith;

  final quranFile = File('${dir.path}/quran.json');
  if (quranFile.existsSync()) {
    final bytes = await quranFile.readAsBytes();
    digest.add(bytes);
    quran = QuranDatasetFile.fromJson(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }
  final hadithFile = File('${dir.path}/hadith.json');
  if (hadithFile.existsSync()) {
    final bytes = await hadithFile.readAsBytes();
    digest.add(bytes);
    hadith = HadithDatasetFile.fromJson(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );
  }
  if (quran == null && hadith == null) {
    throw FormatException(
      'Dataset directory contains neither quran.json nor hadith.json',
    );
  }

  return LoadedDataset(
    manifest: manifest,
    quran: quran,
    hadith: hadith,
    combinedChecksum: digest.finish(),
  );
}

class _Checksum {
  final _builder = BytesBuilder(copy: false);

  void add(List<int> bytes) => _builder.add(bytes);

  String finish() => sha256.convert(_builder.takeBytes()).toString();
}
