import 'package:material_ui/material_ui.dart';

/// UI strings for English and Urdu (interface text only — never scripture).
///
/// Migrating to ARB files is possible later; the delegate contract below
/// (`context.l10n`) is what screens depend on. Arabic remains reserved for
/// Quran/Hadith source text, which is data, not UI strings.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  bool get isUrdu => locale.languageCode == 'ur';

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    assert(result != null, 'AppLocalizations not found in widget tree');
    return result!;
  }

  static const supportedLocales = <Locale>[Locale('en'), Locale('ur')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // Navigation
  String get navHome => _t('Home', 'ہوم');
  String get navQuran => _t('Quran', 'قرآن');
  String get navHadith => _t('Hadith', 'حدیث');
  String get navSaved => _t('Saved', 'محفوظ');
  String get navMore => _t('More', 'مزید');

  // Home dashboard
  String get greeting => _t('Assalamu alaikum', 'السلام علیکم');
  String get welcomeSubtitle => _t(
    'A quiet place to read the Quran and Sunnah.',
    'قرآن اور سنت کی تلاوت کے لیے ایک پرسکون جگہ۔',
  );
  String get continueReading => _t('Continue reading', 'پڑھنا جاری رکھیں');
  String get noReadingYetTitle =>
      _t('No reading position yet', 'ابھی کوئی مطالعہ نہیں');
  String get noReadingYetBody => _t(
    'When you open a surah, your exact reading position will appear here.',
    'جب آپ کوئی سورۃ کھولیں گے تو آپ کی درست جگہ یہاں نظر آئے گی۔',
  );
  String get myJourney => _t('My Quran journey', 'میرا قرآن سفر');
  String get markedAsRead => _t('Ayahs marked as read', 'تلاوت شدہ آیات');
  String get dailyGoal => _t('Daily goal', 'روزانہ کا مقصد');
  String get ayahs => _t('ayahs', 'آیات');
  String get savedVerses => _t('Saved verses', 'محفوظ آیات');
  String get awaitingVerificationTitle =>
      _t('Content awaiting verification', 'تصدیق کے منتظر مواد');
  String get awaitingVerificationBody => _t(
    'Featured verses and narrations will appear here once verified, '
        'licensed datasets are approved. Nothing is shown until its source '
        'can be cited.',
    'تصدیق شدہ اور لائسنس یافتہ ڈیٹا سیٹس کی منظوری کے بعد منتخب آیات اور احادیث یہاں نظر آئیں گی۔ ذریعے کی تصدیق تک کچھ ظاہر نہیں کیا جائے گا۔',
  );
  String get quickActions => _t('Quick actions', 'فوری اقدامات');
  String get readQuran => _t('Read Quran', 'قرآن پڑھیں');
  String get browseHadith => _t('Browse Hadith', 'احادیث دیکھیں');
  String get bookmarks => _t('Bookmarks', 'بک مارکس');
  String get search => _t('Search', 'تلاش');
  String get continueListening => _t('Continue listening', 'سماعت جاری رکھیں');
  String get recentActivity => _t('Recent activity', 'حالیہ سرگرمی');
  String get noActivityYet => _t(
    'Nothing here yet. Verses and narrations you open will be listed here.',
    'ابھی کچھ نہیں ہے۔ آپ جو آیات اور احادیث کھولیں گے وہ یہاں درج ہوں گی۔',
  );

  // Quran shell
  String get surahsTab => _t('Surahs', 'سورتیں');
  String get juzTab => _t('Juz', 'جزء');
  String get searchQuranHint => _t('Search the Quran…', 'قرآن تلاش کریں…');
  String get quranDatasetPendingBody => _t(
    'The complete Arabic Quran will be available here once a verified, '
        'licensed dataset is approved and imported. Surah and juz navigation '
        'will be built on exactly that dataset — never on copied text.',
    'مکمل عربی قرآن یہاں اس وقت دستیاب ہوگا جب تصدیق شدہ اور لائسنس یافتہ ڈیٹا سیٹ منظور ہو کر درآمد کیا جائے گا۔ سورۃ اور جزء کی رہنمائی اسی ڈیٹا سیٹ پر مبنی ہوگی۔',
  );

  // Hadith shell
  String get hadithDatasetPendingBody => _t(
    'Collections appear here once licensed datasets are verified. '
        'References, editions and gradings will be shown exactly as recorded '
        'in the source — never invented.',
    'لائسنس یافتہ ڈیٹا سیٹس کی تصدیق کے بعد مجموعے یہاں نظر آئیں گے۔ حوالے، ایڈیشن اور درجہ بندی ماخذ کے مطابق ہی دکھائے جائیں گے۔',
  );
  String get datasetPendingLicence => _t(
    'Dataset pending licence verification',
    'ڈیٹا سیٹ لائسنس کی تصدیق کے منتظر',
  );
  String get gradingUnavailable => _t(
    'Grading information unavailable.',
    'درجہ بندی کی معلومات دستیاب نہیں۔',
  );

  // Saved
  String get savedQuranTab => _t('Quran', 'قرآن');
  String get savedHadithTab => _t('Hadith', 'حدیث');
  String get historyTab => _t('History', 'تاریخ');
  String get notesTab => _t('Notes', 'نوٹس');
  String get noBookmarksYet => _t(
    'No bookmarks yet. Bookmark a verse or narration and it will be kept here, offline.',
    'ابھی کوئی بک مارک نہیں۔ آیت یا حدیث کو بک مارک کریں اور وہ یہاں محفوظ رہے گی۔',
  );
  String get noHistoryYet => _t(
    'No reading history yet. Surahs and narrations you open will appear here.',
    'ابھی کوئی سرگرمی نہیں۔ آپ جو سورتیں اور احادیث کھولیں گے وہ یہاں نظر آئیں گی۔',
  );
  String get noNotesYet => _t(
    'No notes yet. Your private notes stay on this device.',
    'ابھی کوئی نوٹ نہیں۔ آپ کے ذاتی نوٹس اسی ڈیوائس پر رہتے ہیں۔',
  );

  // Search shell
  String get searchScopeQuran => _t('Quran', 'قرآن');
  String get searchScopeHadith => _t('Hadith', 'حدیث');
  String get searchInitialBody => _t(
    'Search runs entirely on this device over verified datasets. '
        'The searchable index is built when the first licensed dataset is imported.',
    'تلاش مکمل طور پر اسی ڈیوائس پر تصدیق شدہ ڈیٹا پر ہوتی ہے۔ پہلا لائسنس یافتہ ڈیٹا سیٹ درآمد ہونے پر تلاش کا اشاریہ بنے گا۔',
  );
  String get searchNoContentYet => _t(
    'No verified content to search yet.',
    'تلاش کے لیے ابھی تصدیق شدہ مواد دستیاب نہیں۔',
  );

  // Settings / More
  String get appearance => _t('Appearance', 'ظاہری شکل');
  String get theme => _t('Theme', 'تھیم');
  String get themeSystem => _t('System', 'سسٹم');
  String get themeLight => _t('Light', 'روشن');
  String get themeDark => _t('Dark', 'تاریک');
  String get language => _t('Language', 'زبان');
  String get arabicFontSize => _t('Arabic font size', 'عربی خط کا سائز');
  String get translationFontSize =>
      _t('Translation font size', 'ترجمے کے خط کا سائز');
  String get readingPreferences => _t('Reading', 'تلاوت کی ترجیحات');
  String get dailyGoalLabel => _t('Daily reading goal', 'روزانہ تلاوت کا مقصد');
  String get ayahsPerDay => _t('ayahs / day', 'آیات / دن');
  String get translation => _t('Translation', 'ترجمہ');
  String get translationPending =>
      _t('Pending licence verification', 'لائسنس کی تصدیق کے منتظر');
  String get reciter => _t('Reciter', 'قاری');
  String get reciterPending =>
      _t('Audio pending licence verification', 'آڈیو لائسنس کی تصدیق کے منتظر');
  String get contentSources => _t('Content sources', 'مواد کے ذرائع');
  String get privacyPolicy => _t('Privacy', 'رازداری');
  String get reportError => _t('Report a content error', 'غلطی کی اطلاع');
  String get about => _t('About', 'تعارف');
  String get version => _t('Version', 'ورژن');
  String get close => _t('Close', 'بند کریں');
  String get ok => _t('OK', 'ٹھیک ہے');

  // Milestone 3: reader, lists, bookmarks/notes/history
  String get resumeReading => _t('Resume reading', 'تلاوت دوبارہ شروع کریں');
  String get markAsRead => _t('Mark as read', 'تلاوت شدہ نشان زد کریں');
  String get markedAsReadAction => _t('Marked as read', 'تلاوت شدہ');
  String get unmarkAsRead => _t('Undo mark', 'نشان ہٹائیں');
  String get addNote => _t('Add note', 'نوٹ شامل کریں');
  String get editNote => _t('Edit note', 'نوٹ میں ترمیم کریں');
  String get saveNote => _t('Save', 'محفوظ کریں');
  String get deleteNote => _t('Delete note', 'نوٹ حذف کریں');
  String get noteHint => _t('Write a personal note…', 'اپنا ذاتی نوٹ لکھیں…');
  String get noteSavedPrivate =>
      _t('Notes stay only on this device.', 'نوٹس صرف اسی ڈیوائس پر رہتے ہیں۔');
  String get shareAyah => _t('Share ayah', 'آیت شیئر کریں');
  String get bookmarkAyah => _t('Bookmark ayah', 'آیت بک مارک کریں');
  String get removeBookmark => _t('Remove bookmark', 'بک مارک ہٹائیں');
  String get audioPendingTooltip =>
      _t('Audio pending licence verification', 'آڈیو لائسنس کی تصدیق کے منتظر');
  String get loadingQuran => _t('Loading Quran…', 'قرآن لوڈ ہو رہا ہے…');
  String surahTitle(int number) => _t('Surah $number', 'سورۃ $number');
  String juzLabel(int juz) => _t('Juz $juz', 'جزء $juz');
  String startsAt(String reference) =>
      _t('Starts at $reference', 'آغاز: $reference');
  String ayahCountLabel(int count) => _t('$count ayahs', '$count آیات');
  String get searchSurahsHint =>
      _t('Search by number, name…', 'نمبر یا نام سے تلاش کریں…');
  String get noSurahsMatch =>
      _t('No surahs match your search.', 'تلاش سے کوئی سورۃ نہیں ملی۔');
  String get remove => _t('Remove', 'ہٹائیں');
  String get openSource => _t('Open source page', 'ماخذ کا صفحہ کھولیں');
  String get licenseNoticeTitle => _t('Licence notice', 'لائسنس کا نوٹس');
  String get translationEnglishLabel => _t('English', 'انگریزی');
  String get translationUrduLabel => _t('Urdu', 'اردو');
  String get noResultsFound => _t('No results found.', 'کوئی نتیجہ نہیں ملا۔');
  String get tapToSearchHint => _t(
    'Type to search the Quran on this device.',
    'اس ڈیوائس پر قرآن تلاش کرنے کے لیے لکھیں۔',
  );
  String get dataLoadError => _t(
    'Something went wrong loading local data.',
    'مقامی ڈیٹا لوڈ کرنے میں خرابی پیش آئی۔',
  );

  // Milestone 4: hadith library (Arabic-only dataset)
  String get hadithTranslationPendingNotice => _t(
    'English and Urdu translations are not included for this '
        'collection yet: no redistributable translation has been verified. '
        'The Arabic text is shown verbatim from its source.',
    'اس مجموعے کے لیے انگریزی اور اردو تراجم ابھی شامل نہیں ہیں کیونکہ قابلِ اشاعت ترجمے کی تصدیق نہیں ہوئی۔ ذیل میں عربی متن ماخذ سے حرف بہ حرف دکھایا گیا ہے۔',
  );
  String get numberingSchemeLabel => _t('Numbering scheme', 'ترقیم کا نظام');
  String get editionLabel => _t('Edition', 'ایڈیشن');
  String get collectionLabel => _t('Collection', 'مجموعہ');
  String get referenceLabel => _t('Reference', 'حوالہ');
  String get gradingsLabel => _t('Scholarly gradings', 'علمی درجہ بندی');
  String get loadMore => _t('Load more', 'مزید لوڈ کریں');
  String narrationsCountLabel(int count) =>
      _t('$count narrations', '$count احادیث');
  String get searchInCollectionHint =>
      _t('Search in this collection…', 'اس مجموعے میں تلاش کریں…');
  String get shareHadith => _t('Share hadith', 'حدیث شیئر کریں');
  String get bookmarkHadith => _t('Bookmark hadith', 'حدیث بک مارک کریں');

  // Milestone 5: audio + personalization
  String get playAyah => _t('Play ayah', 'آیت چلائیں');
  String get pauseAyah => _t('Pause', 'وقفہ');
  String get playSurah => _t('Play surah', 'سورۃ چلائیں');
  String get downloadSurah =>
      _t('Download surah audio', 'سورۃ کا آڈیو ڈاؤن لوڈ کریں');
  String get downloadingAudio =>
      _t('Downloading audio…', 'آڈیو ڈاؤن لوڈ ہو رہا ہے…');
  String get downloadComplete => _t(
    'Surah audio downloaded for offline listening.',
    'سورۃ کا آڈیو آف لائن سماعت کے لیے ڈاؤن لوڈ ہو گیا۔',
  );
  String get repeatAyah => _t('Repeat ayah', 'آیت دہرائیے');
  String get playbackSpeed => _t('Speed', 'رفتار');
  String get arabicOnlyReading =>
      _t('Arabic only (hide translation)', 'صرف عربی (ترجمہ چھپائیں)');
  String get warmTheme => _t('Warm', 'گرم');
  String get selectReciter => _t('Select reciter', 'قاری منتخب کریں');
  String get continueListeningEmpty => _t(
    'Play a surah in the reader to begin listening.',
    'سننا شروع کرنے کے لیے تلاوت میں کوئی سورۃ چلائیں۔',
  );
  String get failedAyahs => _t('failed', 'ناکام');
  String get audioSourceCredit => _t(
    'Recitation audio: Islamic Network CDN (cdn.islamic.network). '
        'Copyright remains with each reciter/estate.',
    'تلاوت کا آڈیو: اسلامک نیٹ ورک CDN۔ حقِ طباعت ہر قاری/ادارے کے پاس محفوظ ہے۔',
  );

  String get selectedHadithsTitle => _t('Selected Hadiths', 'منتخب احادیث');
  String get explanationLabel => _t('Explanation', 'تشریح');
  String get benefitsLabel => _t('Benefits', 'فوائد');
  String get gradeLabel => _t('Grade (source)', 'درجہ (ماخذ)');

  // Milestone 8: prayer times, qibla, hadith of the day
  String get prayerTimesTitle => _t('Prayer Times', 'اوقاتِ نماز');
  String get prayerFajr => _t('Fajr', 'فجر');
  String get prayerSunrise => _t('Sunrise', 'طلوع');
  String get prayerDhuhr => _t('Dhuhr', 'ظہر');
  String get prayerAsr => _t('Asr', 'عصر');
  String get prayerMaghrib => _t('Maghrib', 'مغرب');
  String get prayerIsha => _t('Isha', 'عشاء');
  String get nextPrayerLabel => _t('Next', 'اگلی نماز');
  String get useMyLocation => _t('Use my location', 'میری لوکیشن استعمال کریں');
  String get locationPrompt => _t(
    'Enable location to see prayer times and the Qibla direction for where you are.',
    'اپنے مقام کے اوقاتِ نماز اور قبلہ رخ دیکھنے کے لیے لوکیشن فعال کریں۔',
  );
  String get locationPermissionDenied => _t(
    'Location permission denied. Prayer times need your location — grant permission in system settings, then try again.',
    'لوکیشن کی اجازت مسترد کر دی گئی۔ اوقاتِ نماز کے لیے آپ کی لوکیشن درکار ہے — سسٹم سیٹنگز سے اجازت دیں اور دوبارہ کوشش کریں۔',
  );
  String get locationPermissionDeniedForever => _t(
    'Location permission is permanently denied. Open system settings → Apps → Quran & Sunnah Companion → Permissions → Location, then try again.',
    'لوکیشن کی اجازت مستقل طور پر مسترد ہے۔ سسٹم سیٹنگز → ایپس → Quran & Sunnah Companion → اجازتیں → لوکیشن کھولیں، پھر دوبارہ کوشش کریں۔',
  );
  String get locationServiceDisabled => _t(
    'Location services are off. Turn on device location, then try again.',
    'لوکیشن سروسز بند ہیں۔ ڈیوائس کی لوکیشن آن کریں اور دوبارہ کوشش کریں۔',
  );
  String get prayerMethodLabel => _t('Calculation method', 'حساب کا طریقہ');
  String get madhabLabel => _t('Madhab (Asr)', 'مسلک (عصر)');
  String get madhabHanafi => _t('Hanafi', 'حنفی');
  String get madhabShafi => _t('Shafi', 'شافعی');
  String get qiblaTitle => _t('Qibla Direction', 'رخِ قبلہ');
  String get qiblaFromNorth =>
      _t('clockwise from North', 'شمال سے گھڑی کی سمت');
  String get compassCalibrateHint => _t(
    'Hint: move the phone in a figure-8 to calibrate the compass.',
    'اشارہ: کمپاس درست کرنے کے لیے فون کو آٹھ (8) کی شکل میں حرکت دیں۔',
  );
  String get hadithOfTheDayTitle => _t('Hadith of the Day', 'آج کی حدیث');

  // Milestone 9: duas section (Quranic supplications by topic)
  String get duasTitle => _t('Duas', 'دعائیں');
  String get duasSubtitle =>
      _t('Quranic supplications by topic', 'موضوع کے اعتبار سے قرآنی دعائیں');
  String get duasSourceNote => _t(
    'Dua texts are Quran verses shown verbatim with their references. '
        'Translations: Saheeh International (EN) · Fateh Muhammad '
        'Jalandhry (UR), per your settings.',
    'دعا کے الفاظ قرآن کی آیات ہیں، حوالے کے ساتھ لفظ بہ لفظ دکھائے گئے ہیں۔ '
        'ترجمہ: آپ کی سیٹنگز کے مطابق صحیح انٹرنیشنل (انگریزی) · فتح محمد جالندھری (اردو)۔',
  );
  String get duaCatMarriage => _t('Marriage & Family', 'شادی اور خاندان');
  String get duaCatSuccess => _t('Success & Ease', 'کامیابی اور آسانی');
  String get duaCatSleep => _t('Sleep & Night', 'نیند اور رات');
  String get duaCatForgiveness => _t('Forgiveness', 'مغفرت');
  String get duaCatProvision => _t('Provision & Sustenance', 'رزق');
  String get duaCatPeace => _t('Peace & Relief', 'سکون اور پریشانی سے نجات');
  String get duaCatGuidance => _t('Guidance', 'ہدایت');
  String get duaCatParents => _t('For Parents', 'والدین کے لیے');
  String get bookmarkDua => _t('Bookmark dua', 'دعا بک مارک کریں');
  String get shareDua => _t('Share dua', 'دعا شیئر کریں');

  String _t(String en, String ur) => isUrdu ? ur : en;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == locale.languageCode,
  );

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
