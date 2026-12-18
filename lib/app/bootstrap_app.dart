import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/database/app_database.dart';
import '../core/database/database_providers.dart';
import '../core/content/seed_service.dart';
import '../features/audio/data/audio_download_service.dart';
import '../features/settings/presentation/settings_providers.dart';
import '../features/audio/domain/audio_playback_service.dart';
import '../features/audio/presentation/audio_providers.dart';
import '../features/search/data/search_repository.dart';
import 'app.dart';
import 'configuration/app_config.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

/// First-frame bootstrap: shows a branded splash immediately while the
/// bundled datasets seed into the local database, then swaps to the app.
/// (QA finding M6: seeding before runApp left the native splash up for the
/// entire first-launch import — minutes under a debug build on a slow
/// emulator — with no feedback.)
class BootstrapApp extends StatefulWidget {
  const BootstrapApp({
    super.key,
    required this.database,
    required this.preferences,
    required this.downloadService,
    required this.audioService,
  });

  final AppDatabase database;
  final SharedPreferences preferences;
  final AudioDownloadService downloadService;
  final AudioPlaybackService audioService;

  @override
  State<BootstrapApp> createState() => _BootstrapAppState();
}

class _BootstrapAppState extends State<BootstrapApp> {
  late final Future<void> _seedFuture;

  @override
  void initState() {
    super.initState();
    _seedFuture = _seed();
  }

  Future<void> _seed() async {
    final stopwatch = Stopwatch()..start();
    try {
      final seededQuran = await SeedService.ensureQuranSeeded(widget.database);
      final seededHadith = await SeedService.ensureHadithSeeded(
        widget.database,
      );
      final seededHadeethEnc = await SeedService.ensureHadeethEncSeeded(
        widget.database,
      );
      if (seededQuran || seededHadith || seededHadeethEnc) {
        await SearchRepository(widget.database).rebuildIndex();
      }
      debugPrint(
        'Seeding finished in ${stopwatch.elapsedMilliseconds}ms '
        '(quran=$seededQuran hadith=$seededHadith hadeethEnc=$seededHadeethEnc)',
      );
    } catch (e, st) {
      // Seeding failure must not crash startup: the app then shows its
      // honest empty states and the failure is logged for diagnosis.
      debugPrint('Dataset seeding failed: $e\n$st');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _seedFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(widget.preferences),
              databaseProvider.overrideWithValue(widget.database),
              audioPlaybackServiceProvider.overrideWithValue(
                widget.audioService,
              ),
              audioDownloadServiceProvider.overrideWithValue(
                widget.downloadService,
              ),
            ],
            child: const QuranSunnahApp(),
          );
        }
        return MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          home: const _BootstrapSplash(),
        );
      },
    );
  }
}

class _BootstrapSplash extends StatelessWidget {
  const _BootstrapSplash();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColorTokens.parchment,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppConfig.appName,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Preparing your library…',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
