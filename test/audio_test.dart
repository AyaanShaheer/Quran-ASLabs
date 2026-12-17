// Audio tests: reciter catalog integrity, fake-service state transitions,
// and download service behaviour against a mock HTTP client (no network,
// no platform audio). Reciter metadata is factual CDN catalogue data.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:quran_sunnah_companion/features/audio/data/audio_download_service.dart';
import 'package:quran_sunnah_companion/features/audio/data/reciter_catalog.dart';
import 'package:quran_sunnah_companion/features/audio/domain/audio_state.dart';

import 'fakes/fake_audio_service.dart';

void main() {
  group('ReciterCatalog', () {
    test('has verified reciters with unique identifiers', () {
      expect(ReciterCatalog.reciters, isNotEmpty);
      final ids = ReciterCatalog.reciters.map((r) => r.identifier).toSet();
      expect(ids.length, ReciterCatalog.reciters.length);
      for (final reciter in ReciterCatalog.reciters) {
        expect(reciter.identifier, startsWith('ar.'));
        expect(reciter.bitrate, isIn([32, 40, 48, 64, 128, 192]));
        expect(reciter.englishName, isNotEmpty);
      }
    });

    test('ayah counts sum to 6236 and global numbering is correct', () {
      expect(ReciterCatalog.ayahCounts, hasLength(114));
      expect(ReciterCatalog.ayahCounts.fold<int>(0, (a, b) => a + b), 6236);
      expect(ReciterCatalog.globalAyahNumber(1, 1), 1);
      expect(ReciterCatalog.globalAyahNumber(2, 1), 8);
      expect(ReciterCatalog.globalAyahNumber(2, 255), 262);
      expect(ReciterCatalog.globalAyahNumber(114, 6), 6236);
    });

    test('unknown reciter id falls back to the first catalog entry', () {
      expect(
        ReciterCatalog.reciterById('ar.nonexistent').identifier,
        ReciterCatalog.reciters.first.identifier,
      );
      expect(ReciterCatalog.reciterById('ar.alafasy').identifier, 'ar.alafasy');
    });
  });

  group('FakeAudioPlaybackService transitions', () {
    test('play, pause, next, previous, repeat, speed, stop', () async {
      final service = FakeAudioPlaybackService();
      final reciter = ReciterCatalog.reciterById('ar.alafasy');

      await service.playSurah(
        surahNumber: 1,
        ayahNumbers: const [1, 2, 3],
        fromAyahIndex: 1,
        reciter: reciter,
      );
      expect(service.current.status, AudioStatus.playing);
      expect(service.current.ayahNumber, 2);
      expect(service.playCalls.single.reciterId, 'ar.alafasy');

      await service.togglePlayPause();
      expect(service.current.status, AudioStatus.paused);
      await service.togglePlayPause();
      expect(service.current.status, AudioStatus.playing);

      await service.next();
      expect(service.current.ayahNumber, 3);
      await service.previous();
      expect(service.current.ayahNumber, 2);

      await service.setRepeatOne(true);
      expect(service.current.repeatOne, isTrue);
      await service.setSpeed(1.25);
      expect(service.current.speed, 1.25);

      await service.stop();
      expect(service.current.hasTrack, isFalse);
      await service.dispose();
    });
  });

  group('AudioDownloadService', () {
    late Directory tempDir;
    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('audio_dl_test');
    });
    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    AudioDownloadService serviceWith(MockClient client) =>
        AudioDownloadService(baseDirectory: tempDir, client: client);

    test('downloads missing ayahs, skips existing, records failures', () async {
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        final url = request.url.toString();
        if (url.endsWith('/3.mp3')) {
          return http.Response('not here', 404);
        }
        return http.Response('fake-mp3-bytes', 200);
      });
      final service = serviceWith(client);
      final reciter = ReciterCatalog.reciterById('ar.alafasy');

      final result = await service.downloadSurah(
        reciter: reciter,
        surahNumber: 1,
        ayahNumbers: const [1, 2, 3],
      );
      expect(result.downloaded, 2);
      expect(result.skipped, 0);
      expect(result.failedGlobalNumbers, [3]);
      expect(service.isDownloaded('ar.alafasy', 1), isTrue);
      expect(service.isDownloaded('ar.alafasy', 2), isTrue);
      expect(service.isDownloaded('ar.alafasy', 3), isFalse);
      expect(requests, 3);

      // Second run: existing files are skipped, only the failure retries.
      final second = await service.downloadSurah(
        reciter: reciter,
        surahNumber: 1,
        ayahNumbers: const [1, 2],
      );
      expect(second.downloaded, 0);
      expect(second.skipped, 2);
      expect(requests, 3);
    });
  });
}
