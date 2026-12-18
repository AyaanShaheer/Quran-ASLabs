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
