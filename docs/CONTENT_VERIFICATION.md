# Content Verification

Deterministic checks run by `tool/` (Dart CLI) **before** any dataset enters
the production database, and again as automated tests. A failed check rejects
the import — the tool never rewrites religious text to make it pass.

## Quran checks

- Surah numbers 1–114 present, ordered, unique per edition (`source_id`).
- Ayah numbering valid and contiguous within each surah; per-surah counts equal
  the manifest's counts (counting convention — e.g. how bismillah rows are
  represented — recorded in the manifest, never assumed silently).
- No duplicate `(surah_id, ayah_number, source_id)`; Arabic text non-empty.
- Every surah/ayah/translation row has `source_id` (+ `dataset_version`);
  every translation has translator + licence attribution.
- Juz/hizb/page metadata present only where the edition defines them exactly;
  juz boundary set matches the manifest (all 30 boundaries accounted for).
- File checksum matches manifest where provided; import is transactional
  (all-or-nothing), row counts reconciled to manifest before commit.

## Hadith checks

- Every narration has a collection; book/chapter references resolve.
- Reference numbers preserved verbatim with an explicit `numbering_scheme`
  (schemes differ across editions/collections — never normalised away).
- Arabic and each translation are separate records; attribution (translator,
  source, licence) present on every translation row.
- Gradings: each row names scholar + grading source; rows without a source are
  rejected, not filled in. Missing grading stays missing.
- Duplicates (same collection + reference + edition) flagged for human review,
  never silently de-duplicated.

## Search-index checks

- Derived/index text may be normalised (diacritics stripped for matching, etc.);
  a test asserts display columns are byte-identical before/after indexing.
- FTS5 and fallback paths return identical reference sets on the fixture corpus.

## Test fixtures

Verification logic is unit-tested against tiny **synthetic-structure fixtures**
(row counts, keys, null-attribution cases) — these fixtures contain no Quranic
or Hadith text. Real-content verification runs only against manifested datasets.
