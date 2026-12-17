# Database Schema (Drift / SQLite)

**Status:** implemented in Milestone 2 (Drift 2.36, `schemaVersion = 1`;
`lib/core/database/tables.dart` + generated `app_database.g.dart`).
All migrations versioned (`schemaVersion` increments; upgrade tests required
from v2 onward). Foreign keys ON (pragma set on open and in `beforeOpen`),
unique constraints + indexes as noted. Types: `int` IDs, `text` content,
Drift `dateTime` columns (UTC instants). Column-name note: the settings
table's key column is `settings_key` (Drift reserves `key`).

## Quran

```sql
surahs(id PK, name_arabic, name_english, transliteration,
       revelation_type, ayah_count, source_id FK→sources)
ayahs(id PK, surah_id FK, ayah_number, arabic_text, juz_number, hizb_number,
      page_number NULL,             -- only if edition supports it exactly
      source_id FK, dataset_version,
      UNIQUE(surah_id, ayah_number, source_id))
translations(id PK, ayah_id FK, language_code, translator, translation_text,
             edition, source_id FK, license_id FK, UNIQUE(ayah_id, language_code, source_id))
```

## Hadith

```sql
hadith_collections(id PK, collection_name, original_name, description, source_id FK, edition)
hadith_books(id PK, collection_id FK, book_number, book_name, source_id FK)
hadith_chapters(id PK, book_id FK, chapter_number, chapter_name, source_id FK)  -- if source provides chapters
hadith_narrations(id PK, collection_id FK, book_id FK, chapter_id FK NULL,
      reference_number TEXT,        -- preserved verbatim; numbering schemes differ
      arabic_text NULL, numbering_scheme, edition, source_id FK)
hadith_translations(id PK, narration_id FK, language_code, translator, translation_text, source_id FK, license_id FK,
      UNIQUE(narration_id, language_code, source_id))
hadith_gradings(id PK, narration_id FK, grading, scholar, grading_source, edition, notes)
      -- one row per scholar assessment; NEVER merged, NEVER auto-filled
```

## Personal data (local-only)

```sql
bookmarks(id PK, content_type CHECK IN ('ayah','hadith','position'), content_id, created_at,
      UNIQUE(content_type, content_id))
reading_progress(id PK, surah_id FK, ayah_number, last_read_at, explicitly_marked_read,
      UNIQUE(surah_id, ayah_number))
personal_notes(id PK, content_type, content_id, note, created_at, updated_at, UNIQUE(content_type, content_id))
reading_sessions(id PK, start_position, end_position, started_at, ended_at)
sources(id PK, name, url, dataset_version, language, edition, license_id FK, attribution, checksum, verified_at)
licenses(id PK, name, url_or_reference, terms_summary, redistribution_ok INT)
app_settings_entries(id PK, settings_key UNIQUE, value)  -- DB-side settings;
     UI settings (theme/locale/fonts/goal) currently live in SharedPreferences
     (Milestone 1 SettingsRepository) and will migrate here only if needed
```

## Indexes & search

- Indexes: `ayahs(surah_id, ayah_number)`, `ayahs(juz_number)`,
  `translations(ayah_id, language_code)`, `hadith_narrations(collection_id, book_id)`,
  `hadith_translations(narration_id, language_code)`, `bookmarks(content_type)`.
- Search: one derived FTS5 virtual table `search_fts(kind, reference, body)`
  (`tokenize='unicode61 remove_diacritics 2'`), populated from source tables
  by `SearchRepository.rebuildIndex()`; **normalisation lives only there** —
  displayed text always comes from source tables and is never altered.
  FTS5 availability is probed at runtime per platform (`temp` virtual-table
  probe); fallback is parameterised `LIKE` search. Both paths are tested and
  return identical references on the fixture corpus (M2 search_test.dart).
  Known fallback limitation: LIKE does not fold Arabic diacritics, so
  diacritic-insensitive matching applies only on the FTS5 path.
- Surah ayah counts, juz boundaries, and counts-per-manifest are validated by
  `tool/` verifier, not trusted from import files (see `CONTENT_VERIFICATION.md`).
