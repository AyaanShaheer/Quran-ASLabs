import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/bootstrap_app.dart';
import 'core/database/app_database.dart';
import 'features/audio/data/audio_download_service.dart';
import 'features/audio/data/just_audio_playback_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  final documentsDir = await getApplicationDocumentsDirectory();
  final database = AppDatabase.openFile(
    File('${documentsDir.path}/quran_sunnah.db'),
  );
  final downloadService = AudioDownloadService(
    baseDirectory: Directory('${documentsDir.path}/audio'),
  );
  final audioService = JustAudioPlaybackService(
    preferences: preferences,
    localPathFor: downloadService.localPathFor,
  );

  runApp(
    BootstrapApp(
      database: database,
      preferences: preferences,
      downloadService: downloadService,
      audioService: audioService,
    ),
  );
}
