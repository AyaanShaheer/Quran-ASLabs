import 'dart:io';

import 'package:quran_sunnah_companion/core/content/content_verifier.dart';

import '_dataset_io.dart';

/// Usage: dart run tool/verify_dataset.dart `<dataset_dir>`
///
/// Prints every verification issue and exits 1 if any error is present.
/// Verification never modifies the dataset.
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/verify_dataset.dart `<dataset_dir>`');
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

  const verifier = ContentVerifier();
  final reports = <VerificationReport>[
    if (loaded.quran != null)
      verifier.verifyQuran(
        loaded.manifest,
        loaded.quran!,
        actualChecksumSha256: loaded.combinedChecksum,
      ),
    if (loaded.hadith != null)
      verifier.verifyHadith(
        loaded.manifest,
        loaded.hadith!,
        actualChecksumSha256: loaded.combinedChecksum,
      ),
  ];
  if (reports.isEmpty) {
    reports.add(
      verifier.verifyManifest(
        loaded.manifest,
        actualChecksumSha256: loaded.combinedChecksum,
      ),
    );
  }

  var valid = true;
  for (final report in reports) {
    valid = valid && report.isValid;
    for (final issue in report.issues) {
      stdout.writeln(issue);
    }
  }
  stdout.writeln(
    valid
        ? 'OK: dataset passes verification (status=${loaded.manifest.verificationStatus}).'
        : 'FAILED: dataset has verification errors (see above).',
  );
  exitCode = valid ? 0 : 1;
}
