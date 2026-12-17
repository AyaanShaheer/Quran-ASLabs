# tool/

Deterministic dataset import + verification CLIs (Milestone 2). Logic lives
in `lib/core/content/` (pure verifier + transactional importer) and is
unit-tested; these files are thin command-line wrappers.

## Dataset directory format (one source per directory)

```
<dataset_dir>/
  manifest.json   # see docs/CONTENT_SOURCES.md (verification_status gate)
  quran.json      # XOR hadith.json — one source dataset per directory
```

Combined checksum compared against the manifest is SHA-256 over the data
file bytes (`quran.json` then `hadith.json`).

## Usage

```bat
:: verify only (never modifies anything)
dart run tool\verify_dataset.dart <dataset_dir>

:: import (refuses unverified/invalid/unlicensed/duplicate datasets)
dart run tool\import_dataset.dart <dataset_dir> <db_path>
```

On this machine use the full Dart path: `C:\src\flutter\bin\dart.bat`.

## Gates (import refuses, DB untouched, on any failure)

1. `manifest.json` `verification_status` must be `"verified"` — licences are
   reviewed and recorded in `docs/CONTENT_LICENSES.md` by a human first.
2. Dataset must pass every check in `docs/CONTENT_VERIFICATION.md`.
3. The licence named in the manifest must already be registered in the DB.
4. Same source name + dataset version must not already be imported.

**Currently no real dataset has passed these gates** — every licence row in
`docs/CONTENT_LICENSES.md` is still `UNVERIFIED`, so no content import has
happened. Tests use synthetic structural fixtures only (`test/fixtures.dart`).
