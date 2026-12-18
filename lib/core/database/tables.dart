import 'package:drift/drift.dart';

/// Drift table definitions — the schema contract of docs/DATABASE_SCHEMA.md.
///
/// Content tables always carry provenance (`source_id`, licence links, edition
/// / dataset version). Personal-data tables hold only local user data.
/// No table assumes translations or gradings share metadata across sources.

@TableIndex(name: 'idx_licences_name', columns: {#name})
class Licenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get referenceUrl => text().nullable()();
  TextColumn get termsSummary => text().withLength(min: 1)();
  BoolColumn get redistributionOk =>
      boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {name},
  ];
}

@TableIndex(name: 'idx_sources_name_version', columns: {#name, #datasetVersion})
class Sources extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get url => text().nullable()();
  TextColumn get datasetVersion => text().withLength(min: 1, max: 100)();
  TextColumn get language => text().withLength(min: 1, max: 20)();
  TextColumn get edition => text().nullable()();
  IntColumn get licenseId => integer().references(Licenses, #id)();
  TextColumn get attribution => text().withLength(min: 1)();
  TextColumn get checksum => text().nullable()();
  TextColumn get recordCountsJson => text().nullable()();
  DateTimeColumn get verifiedAt => dateTime().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {name, datasetVersion},
  ];
}

@TableIndex(name: 'idx_surahs_source_number', columns: {#sourceId, #number})
class Surahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get number => integer()(); // 1..114 within the source edition
  TextColumn get nameArabic => text().withLength(min: 1)();
  TextColumn get nameEnglish => text().nullable()();
  TextColumn get transliteration => text().nullable()();
  TextColumn get revelationType =>
      text().nullable()(); // e.g. Meccan/Medinan as sourced
  IntColumn get ayahCount => integer()();

  /// The surah's bismillah exactly as recorded by the source edition
  /// (null for surahs 1 and 9 in Tanzil; wording/form varies by surah).
  TextColumn get bismillahText => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceId, number},
  ];
}

@TableIndex(name: 'idx_ayahs_surah_number', columns: {#surahId, #ayahNumber})
@TableIndex(name: 'idx_ayahs_juz', columns: {#juzNumber})
class Ayahs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get ayahNumber => integer()();
  TextColumn get arabicText => text().withLength(min: 1)();
  IntColumn get juzNumber => integer().nullable()();
  IntColumn get hizbNumber => integer().nullable()();

  /// Only set when the source edition defines page numbers exactly.
  IntColumn get pageNumber => integer().nullable()();
  TextColumn get datasetVersion => text().withLength(min: 1, max: 100)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceId, surahId, ayahNumber},
  ];
}

@TableIndex(
  name: 'idx_translations_ayah_lang',
  columns: {#ayahId, #languageCode},
)
class Translations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ayahId => integer().references(Ayahs, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get licenseId => integer().references(Licenses, #id)();
  TextColumn get languageCode => text().withLength(min: 1, max: 20)();
  TextColumn get translator => text().withLength(min: 1)();
  TextColumn get translationText => text().withLength(min: 1)();
  TextColumn get edition => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {ayahId, languageCode, sourceId},
  ];
}

@TableIndex(name: 'idx_collections_source_name', columns: {#sourceId, #name})
class HadithCollections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sourceId => integer().references(Sources, #id)();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get originalName => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get edition => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {sourceId, name},
  ];
}

@TableIndex(
  name: 'idx_books_collection_number',
  columns: {#collectionId, #bookNumber},
)
class HadithBooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get collectionId => integer().references(HadithCollections, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get bookNumber => integer()();
  TextColumn get bookName => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {collectionId, bookNumber, sourceId},
  ];
}

class HadithChapters extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().references(HadithBooks, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get chapterNumber => integer().nullable()();
  TextColumn get chapterName => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {bookId, chapterNumber, sourceId},
  ];
}

@TableIndex(
  name: 'idx_narrations_collection_book',
  columns: {#collectionId, #bookId},
)
class HadithNarrations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get collectionId => integer().references(HadithCollections, #id)();

  /// Nullable: some lawful sources (e.g. Open-Hadith-Data) provide flat
  /// narration sequences with no book structure. Never fabricated.
  IntColumn get bookId => integer().nullable().references(HadithBooks, #id)();
  IntColumn get chapterId =>
      integer().nullable().references(HadithChapters, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  TextColumn get referenceNumber => text().withLength(min: 1)();
  TextColumn get numberingScheme => text().withLength(min: 1)();
  TextColumn get edition => text().nullable()();
  TextColumn get arabicText => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {collectionId, referenceNumber, numberingScheme, sourceId},
  ];
}

@TableIndex(
  name: 'idx_hadith_translations_narration_lang',
  columns: {#narrationId, #languageCode},
)
class HadithTranslations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get narrationId => integer().references(HadithNarrations, #id)();
  IntColumn get sourceId => integer().references(Sources, #id)();
  IntColumn get licenseId => integer().references(Licenses, #id)();
  TextColumn get languageCode => text().withLength(min: 1, max: 20)();
  TextColumn get translator => text().withLength(min: 1)();
  TextColumn get translationText => text().withLength(min: 1)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {narrationId, languageCode, sourceId},
  ];
}

/// One row per scholarly grading. Rows are never merged across scholars and
/// never auto-filled: a missing grading simply has no row.
class HadithGradings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get narrationId => integer().references(HadithNarrations, #id)();
  TextColumn get grading => text().withLength(min: 1)();
  TextColumn get scholar => text().withLength(min: 1)();
  TextColumn get gradingSource => text().withLength(min: 1)();
  TextColumn get edition => text().nullable()();
  TextColumn get notes => text().nullable()();
}

@TableIndex(name: 'idx_bookmarks_type', columns: {#contentType})
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 'ayah' | 'hadith' | 'position' — validated in the repository layer.
  TextColumn get contentType => text().withLength(min: 1, max: 20)();
  IntColumn get contentId => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {contentType, contentId},
  ];
}

class ReadingProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get ayahNumber => integer()();
  DateTimeColumn get lastReadAt => dateTime()();

  /// True only when the user explicitly marked the ayah as read.
  BoolColumn get explicitlyMarkedRead =>
      boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {surahId, ayahNumber},
  ];
}

class PersonalNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get contentType => text().withLength(min: 1, max: 20)();
  IntColumn get contentId => integer()();
  TextColumn get note => text().withLength(min: 1)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {contentType, contentId},
  ];
}

/// Positions are stored as 'surah:ayah' / hadith references as text, because
/// a session can span content types (see docs/DATABASE_SCHEMA.md).
class ReadingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get startPosition => text().withLength(min: 1)();
  TextColumn get endPosition => text().withLength(min: 1)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
}

/// Selected narrations from HadeethEnc (verbatim republication under their
/// Terms and Policies — see docs/CONTENT_LICENSES.md). All text fields are
/// stored exactly as published; nothing is edited or machine-translated.
@TableIndex(name: 'idx_hadeethenc_source_id', columns: {#hadeethEncId})
class HadeethEncEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The source's own numeric id (from its browse URL).
  IntColumn get hadeethEncId => integer()();
  TextColumn get titleAr => text().withLength(min: 1)();
  TextColumn get titleEn => text().nullable()();
  TextColumn get titleUr => text().nullable()();
  TextColumn get matnAr => text().withLength(min: 1)();
  TextColumn get matnEn => text().nullable()();
  TextColumn get matnUr => text().nullable()();
  TextColumn get explanationAr => text().nullable()();
  TextColumn get explanationEn => text().nullable()();
  TextColumn get explanationUr => text().nullable()();
  TextColumn get benefitsAr => text().nullable()();
  TextColumn get benefitsEn => text().nullable()();
  TextColumn get benefitsUr => text().nullable()();
  TextColumn get gradeAr => text().nullable()();
  TextColumn get gradeEn => text().nullable()();
  TextColumn get gradeUr => text().nullable()();
  TextColumn get takhrijAr => text().nullable()();
  TextColumn get takhrijEn => text().nullable()();
  TextColumn get takhrijUr => text().nullable()();
  TextColumn get link => text().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {hadeethEncId},
  ];
}

/// Key/value store for DB-side settings (versioned keys). The UI-settings
/// SharedPreferences store from Milestone 1 remains the settings UI source;
/// this table exists for future dataset/engine settings.
class AppSettingsEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get settingsKey => text().withLength(min: 1, max: 100)();
  TextColumn get value => text().withLength(min: 1)();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {settingsKey},
  ];
}
