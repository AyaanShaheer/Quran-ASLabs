// Milestone 1+3 shell tests: five-destination navigation, Quran list +
// reader over a fixture-seeded DB, theme persistence, Urdu RTL.
//
// NOTE on pumping: the app now watches Drift streams, which schedule
// zero-duration timers on dispose. `pumpAndSettle` does not terminate
// reliably against those, so tests use bounded manual pumps and flush
// the disposal timers before each test ends (pending-timer invariant).

import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:quran_sunnah_companion/app/app.dart';
import 'package:quran_sunnah_companion/app/bootstrap_app.dart';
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

Future<SharedPreferences> _pumpApp(WidgetTester tester) async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // Tall phone-sized viewport so the (lazy) dashboard ListView builds fully.
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  // Seed an in-memory database with the synthetic fixture dataset.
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
  await DatasetImporter(db).importQuran(fixtureManifest(), validQuranFixture());
  await DatasetImporter(db).importHadeethEnc(
    fixtureManifest(
      recordCounts: const {},
      sourceName: 'Fixture HadeethEnc (synthetic)',
      datasetVersion: 'fixture-he-1',
      licenseTermsSummary: 'fixture terms recorded by a human reviewer',
      licenseRedistributionOk: true,
    ),
    fixtureHadeethEncEntries(),
  );
  await DatasetImporter(db).importHadith(
    fixtureManifest(
      recordCounts: const {},
      sourceName: 'Fixture Hadith Source (synthetic)',
      datasetVersion: 'fixture-hadith-1',
    ),
    validHadithFixture(),
  );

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
            baseDirectory: Directory.systemTemp.createTempSync('widget_audio'),
          ),
        ),
      ],
      child: const QuranSunnahApp(),
    ),
  );
  await _settle(tester);
  return prefs;
}

void main() {
  testWidgets('bootstrap shows splash then swaps to the app', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Pre-seed source rows so BootstrapApp's seeding check returns fast.
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final licenseId = await db
        .into(db.licenses)
        .insert(
          LicensesCompanion.insert(
            name: 'Fixture Licence v1',
            termsSummary: 'fixture terms',
            redistributionOk: const Value(true),
          ),
        );
    for (final (name, version) in [
      (
        'Tanzil Project — Quran Text (Uthmani) + Translations',
        'tanzil-uthmani-1.1-translations-1',
      ),
      ('Open-Hadith-Data (mhashim6)', 'ohd-mushakkala-master-2026-12-16'),
    ]) {
      await db
          .into(db.sources)
          .insert(
            SourcesCompanion.insert(
              name: name,
              datasetVersion: version,
              language: 'ar',
              licenseId: licenseId,
              attribution: 'fixture attribution',
            ),
          );
    }
    final fakeAudio = FakeAudioPlaybackService();
    addTearDown(fakeAudio.dispose);

    await tester.pumpWidget(
      BootstrapApp(
        database: db,
        preferences: prefs,
        downloadService: AudioDownloadService(
          baseDirectory: Directory.systemTemp.createTempSync('bootstrap_dl'),
        ),
        audioService: fakeAudio,
      ),
    );
    // First frame is the branded splash, never a blank/native-only screen.
    expect(find.text('Preparing your library…'), findsOneWidget);

    for (
      var i = 0;
      i < 40 && find.text('Assalamu alaikum').evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Assalamu alaikum'), findsOneWidget);
    await _flushDisposal(tester);
  });

  testWidgets('shows five destinations and the home dashboard', (tester) async {
    await _pumpApp(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Quran'), findsWidgets);
    expect(find.text('Hadith'), findsWidgets);
    expect(find.text('Saved'), findsWidgets);
    expect(find.text('More'), findsWidgets);

    // Home dashboard (M8 layout): greeting, Hadith of the Day with
    // translation, prayer-times location prompt, continue reading.
    expect(find.text('Assalamu alaikum'), findsOneWidget);
    expect(find.text('Hadith of the Day'), findsOneWidget);
    expect(find.textContaining('fixture english narration'), findsWidgets);
    expect(find.text('Use my location'), findsWidgets);
    expect(find.text('Continue reading'), findsOneWidget);

    await _flushDisposal(tester);
  });

  testWidgets('Quran tab lists seeded surahs and the reader opens', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.menu_book_outlined),
      ),
    );
    await _settle(tester);

    // Journey dashboard lives in the Quran section now (M8).
    expect(find.text('My Quran journey'), findsOneWidget);
    expect(find.text('Surahs'), findsOneWidget);
    expect(find.text('Juz'), findsOneWidget);
    // Fixture nameArabic == displayName, so each appears twice (title + name).
    expect(find.text('FixtureSurahAlpha'), findsWidgets);
    expect(find.text('FixtureSurahBeta'), findsWidgets);

    await tester.tap(find.text('FixtureSurahAlpha').first);
    await _settle(tester);

    // Reader shows source Arabic + translation from the local dataset.
    expect(find.text('fixture alpha one'), findsOneWidget);
    expect(
      find.textContaining('fixture translation calm dawn'),
      findsOneWidget,
    );

    // Per-ayah audio: tapping play starts the fake player and the mini
    // player appears with the current reference.
    await tester.tap(find.byIcon(Icons.play_circle_outline).first);
    await _settle(tester);
    expect(find.textContaining('1:1'), findsWidgets);
    expect(find.byIcon(Icons.pause), findsOneWidget);

    await _flushDisposal(tester);
  });

  testWidgets('Hadith tab opens collection and narration detail', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.library_books_outlined),
      ),
    );
    await _settle(tester);
    expect(find.text('Fixture Collection'), findsOneWidget);

    await tester.tap(find.text('Fixture Collection'));
    await _settle(tester);
    expect(find.text('fixture narration alpha text'), findsWidgets);

    await tester.tap(find.text('fixture narration alpha text').first);
    await _settle(tester);
    // n1 carries a fixture grading (scholar + source kept separate).
    expect(
      find.text('Fixture Scholar — Fixture Grading Source'),
      findsOneWidget,
    );
    expect(find.text('fixture-grade-a'), findsOneWidget);

    await _flushDisposal(tester);
  });

  testWidgets('dark theme selection persists to SharedPreferences', (
    tester,
  ) async {
    final prefs = await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.more_horiz).first);
    await _settle(tester);
    await tester.tap(find.text('Dark'));
    await _settle(tester);

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(prefs.getString('app_settings_v1'), contains('"themeMode":"dark"'));

    await _flushDisposal(tester);
  });

  testWidgets('Urdu language switches UI strings and RTL direction', (
    tester,
  ) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.more_horiz).first);
    await _settle(tester);
    await tester.tap(find.text('اردو'));
    await _settle(tester);

    final directionality = tester.widget<Directionality>(
      find.byType(Directionality).first,
    );
    expect(directionality.textDirection, TextDirection.rtl);
    // Bottom-nav labels are now Urdu.
    expect(find.text('مزید'), findsWidgets);

    await _flushDisposal(tester);
  });
}
