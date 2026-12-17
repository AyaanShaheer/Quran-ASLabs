import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../domain/reciter_info.dart';
import 'reciter_catalog.dart';

class DownloadResult {
  const DownloadResult({
    required this.downloaded,
    required this.skipped,
    required this.failedGlobalNumbers,
  });

  final int downloaded;
  final int skipped;
  final List<int> failedGlobalNumbers;
}

/// Downloads per-ayah MP3s from the Islamic Network CDN to the device for
/// offline listening (user-initiated, per surah). Files are cached under
/// `<documents>/audio/<reciter>/<globalAyah>.mp3` and reused on later plays
/// — the CDN is asked for each file at most once by this app.
class AudioDownloadService {
  AudioDownloadService({required this.baseDirectory, http.Client? client})
    : _client = client ?? http.Client();

  final Directory baseDirectory;
  final http.Client _client;

  static Future<AudioDownloadService> create() async {
    final documents = await getApplicationDocumentsDirectory();
    return AudioDownloadService(
      baseDirectory: Directory('${documents.path}/audio'),
    );
  }

  String localPathFor(String reciterId, int globalAyahNumber) =>
      '${baseDirectory.path}/$reciterId/$globalAyahNumber.mp3';

  bool isDownloaded(String reciterId, int globalAyahNumber) =>
      File(localPathFor(reciterId, globalAyahNumber)).existsSync();

  /// Downloads every ayah of [surahNumber] for [reciter] sequentially
  /// (gentle on the CDN rate limits). [onProgress] reports (done, total).
  Future<DownloadResult> downloadSurah({
    required ReciterInfo reciter,
    required int surahNumber,
    required List<int> ayahNumbers,
    void Function(int done, int total)? onProgress,
  }) async {
    var downloaded = 0;
    var skipped = 0;
    final failed = <int>[];
    var done = 0;
    for (final ayahNumber in ayahNumbers) {
      final global = ReciterCatalog.globalAyahNumber(surahNumber, ayahNumber);
      final path = localPathFor(reciter.identifier, global);
      final file = File(path);
      if (file.existsSync()) {
        skipped++;
      } else {
        try {
          await file.parent.create(recursive: true);
          final response = await _client.get(reciter.ayahAudioUri(global));
          if (response.statusCode != 200) {
            throw HttpException(
              'HTTP ${response.statusCode}',
              uri: response.request?.url,
            );
          }
          await file.writeAsBytes(response.bodyBytes, flush: true);
          downloaded++;
        } catch (_) {
          failed.add(global);
          if (file.existsSync()) {
            // Remove partial files so a retry starts clean.
            await file.delete();
          }
        }
      }
      done++;
      onProgress?.call(done, ayahNumbers.length);
    }
    return DownloadResult(
      downloaded: downloaded,
      skipped: skipped,
      failedGlobalNumbers: failed,
    );
  }
}
