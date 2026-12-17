# Content Sources & Import Policy

**Current status (Milestone 3): one dataset approved and imported.**
`assets/data/quran-tanzil-1.1/` — Tanzil Uthmani v1.1 Arabic (CC-BY 3.0,
verbatim) + Saheeh International (EN) and Fateh Muhammad Jalandhry (UR)
translations under Tanzil's Translations Terms (non-commercial use;
this app is free with no ads/purchases). Built by
`tool/build_quran_dataset.dart`; see `CONTENT_LICENSES.md` L-01…L-03 for
the recorded review. Quran Foundation API content was **rejected** for
bundling (L-09). AlQuran Cloud API is used only as the translation
acquisition channel and an Arabic cross-check oracle.

## Candidate sources (to investigate — not permissions)

| Candidate | URL | Role | Status |
|---|---|---|---|
| Tanzil | https://tanzil.net/ | Arabic Quran text (+ translations) | ⛔ licence/redistribution unverified |
| Quran Foundation API | https://api-docs.quran.com/ | Quran data/audio API | ⛔ API terms ≠ redistribution rights; unverified |
| Sunnah.com developers | https://sunnah.com/developers | Hadith reference/API | ⛔ terms unverified; no scraping |

Investigating a candidate means reading its official terms yourself and
recording answers — never assuming. Website copying/scraping a whole
collection is prohibited regardless of convenience.

## Pre-import gate (all must pass)

1. Official licence text examined; **mobile-app redistribution** explicitly permitted.
2. **Offline** redistribution permitted (bundled asset or downloadable pack).
3. Attribution requirements captured verbatim.
4. Exact edition + dataset version identified; original numbering preserved.
5. Restrictions (commercial use, derivatives, share-alike, revocation) documented.
6. Product-owner approval recorded. Unclear ⇒ **do not import**.

## Source manifest (one per imported dataset, kept in `assets/data/<dataset>/manifest.json` + summarised here)

```json
{
  "source_name": "", "source_url": "", "dataset_version": "",
  "language": "", "edition": "", "license": "", "attribution_requirements": "",
  "import_date": "", "source_checksum_sha256": "", "verification_status": "pending|verified|rejected",
  "record_counts": {}, "numbering_scheme": "", "restrictions": [],
  "license_terms_summary": "", "license_reference_url": "",
  "license_redistribution_ok": false, "scope": "full_quran"
}
```

Field notes (implemented in Milestone 2, `lib/core/content/`):

- `license_terms_summary` / `license_reference_url` /
  `license_redistribution_ok`: the reviewer's recorded verdict from
  `CONTENT_LICENSES.md`. The importer registers the licence row from these
  only for `"verified"` manifests; unknown licence without terms ⇒ refusal.
- `scope`: `"full_quran"` (default; verifier demands 114 surahs, contiguous
  ayahs matching declared counts, all 30 juz represented) or `"partial"`
  (fixtures/legitimately partial datasets, never presented as complete).
- `source_checksum_sha256` is checked against SHA-256 over the data-file
  bytes (`quran.json` then `hadith.json`) computed by `tool/_dataset_io.dart`;
  absent checksum is a warning, mismatch is a hard error.

## Import pipeline (Milestone 2, deterministic)

`tool/import_dataset` reads only manifested files → validates (`CONTENT_VERIFICATION.md`)
→ loads into Drift in a transaction → builds search indexes → fails loudly on
any mismatch. The publisher's religious text is never rewritten; fixes are
upstream or the dataset is rejected.

## In-app transparency

Settings → Content sources renders manifest data (name, edition, version,
attribution) for every shipped dataset. Share cards carry the same attribution.
