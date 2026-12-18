// Accessibility / text-scale checks (Milestone 6 QA):
// - Small phone viewport (360x640) with 2.0x system text scaling must not
//   overflow on Home, Quran list, or the reader.
// - Icon-only controls expose semantics labels (tooltips).
// Seeded with synthetic fixtures only (see fixtures.dart).

import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_sunnah_companion/app/app.dart';
import 'package:quran_sunnah_companion/core/content/dataset_importer.dart';
import 'package:quran_sunnah_companion/core/database/app_database.dart';
import 'package:quran_sunnah_companion/core/database/database_providers.dart';
import 'package:quran_sunnah_companion/features/audio/data/audio_download_service.dart';
import 'package:quran_sunnah_companion/features/audio/presentation/audio_providers.dart';
import 'package:quran_sunnah_companion/features/settings/presentation/settings_providers.dart';

import 'fakes/fake_audio_service.dart';
import 'fixtures.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 30; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _flushDisposal(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(const Duration(milliseconds: 1));
}

void main() {
  testWidgets('no overflow at 360x640 with 2x text scale; controls labelled', (
    tester,
  ) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.memory();
    addTearDown(db.close);
    await db
        .into(db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: 'Fixture Licence v1',
            termsSummary: 'fixture terms',
            redistributionOk: const Value(true),
          ),
        );
    await DatasetImporter(db)
        .importQuran(fixtureManifest(), validQuranFixture());
    final fakeAudio = FakeAudioPlaybackService();
    addTearDown(fakeAudio.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          databaseProvider.overrideWithValue(db),
          audioPlaybackServiceProvider.overrideWithValue(fakeAudio),
          audioDownloadServiceProvider.overrideWithValue(
            AudioDownloadService(
              baseDirectory: Directory.systemTemp.createTempSync('a11y_audio'),
            ),
          ),
        ],
        child: const QuranSunnahApp(),
      ),
    );
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'Home overflow at 2x');

    // Quran list at 2x.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.menu_book_outlined),
      ),
    );
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'Surah list overflow at 2x');

    // Reader at 2x (first surah sits below the Journey card at this size).
    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, -400),
      1000,
    );
    await _settle(tester);
    await tester.tap(find.text('FixtureSurahAlpha').first);
    await _settle(tester);
    expect(tester.takeException(), isNull, reason: 'Reader overflow at 2x');
    expect(find.text('fixture alpha one'), findsOneWidget);

    // Semantics: reader icon buttons carry tooltip labels (which become
    // their screen-reader labels via IconButton's Tooltip).
    expect(find.byTooltip('Bookmark'), findsWidgets);
    expect(find.byTooltip('Play ayah'), findsWidgets);
    expect(find.byTooltip('Share'), findsWidgets);

    await _flushDisposal(tester);
  });
}
