# Quran & Sunnah Companion

A free, offline-first, privacy-respecting Flutter application for reading the
Quran (Arabic + licensed translations), exploring authentic Hadith collections,
searching, bookmarking, and tracking explicit reading progress.

> **Status: Milestone 6 — QA complete.** Verified end-to-end on an Android
> emulator (Pixel 3a/API 34): fresh-install seeding, reading, real audio
> streaming, bookmarks, Hadith, Urdu RTL, airplane-mode offline use —
> 61/61 tests pass. Seven defects found in QA were fixed (see
> `docs/QA_M6_REPORT.md`). Next: Milestone 7 release engineering.

## Non-negotiable principles

1. **No AI in the shipped app.** No LLMs, chatbots, RAG, embeddings, AI
   translations, AI tafsir, or AI-generated religious answers — ever.
2. **Content integrity first.** Never fabricate, paraphrase, or auto-fix Quran
   or Hadith text. Every record carries provenance (source, edition, dataset
   version, license). Unlicensed/unverified content is not imported; the UI
   shows clearly-labelled empty states instead.
3. **Offline-first.** Core reading works with no network and no account.
4. **Privacy.** No ads, no tracking, no compulsory account, no unnecessary
   permissions. Personal data (notes, bookmarks, progress) stays on-device.
5. **Source transparency.** Translations and narrations always show their
   attribution, including in share cards.

## Planned stack

Flutter / Dart · Material 3 + custom design system · Riverpod · GoRouter ·
Drift (SQLite) · just_audio · flutter_localizations. No backend, no Firebase
in v1. See `docs/ARCHITECTURE.md` for rationale and alternatives.

## Project layout (planned, Milestone 1)

```
lib/
  main.dart
  app/        router, theme, localization, configuration
  core/       database, error, constants, utilities, widgets, services
  features/   home, quran, hadith, bookmarks, reading_progress, audio, settings, search
  shared/     models, widgets, extensions
assets/       fonts, icons, illustrations, patterns, data
docs/         product, architecture, design, content, distribution, testing docs
test/  integration_test/  tool/  (content import/verification tools)
```

## Documentation

| Document | Purpose |
|---|---|
| `docs/ENVIRONMENT_REPORT.md` | Milestone 0 machine inspection + blockers |
| `docs/PRD.md` | Product requirements |
| `docs/ARCHITECTURE.md` | Architecture, layers, decisions |
| `docs/UI_UX_SPEC.md` | Navigation, screens, flows |
| `docs/DESIGN_SYSTEM.md` | Colour/typography/spacing tokens |
| `docs/DATABASE_SCHEMA.md` | Drift schema, indexes, migrations |
| `docs/CONTENT_SOURCES.md` | Candidate sources + import manifest format |
| `docs/CONTENT_LICENSES.md` | Per-source licensing ledger (all pending) |
| `docs/CONTENT_VERIFICATION.md` | Deterministic dataset validation rules |
| `docs/DISTRIBUTION.md` | Android APK/AAB + iOS release process |
| `docs/TESTING.md` | Test strategy per milestone |
| `docs/DEVELOPMENT_ROADMAP.md` | Milestones 0–7 with exit criteria |
| `AGENTS.md` | Rules for any coding agent/human contributor |

## Current blockers

- **Hadith translations/gradings licences are unverified** (L-07 in
  `docs/CONTENT_LICENSES.md`): hadith detail shows Arabic only, stated
  in-app, until a lawful translation source is verified. Quran
  (L-01…L-03), Arabic hadith (L-05/L-06, ODbL) and audio streaming
  (L-04) licences are verified and documented there.
- **No public signing key exists yet** — see `docs/RELEASE_SIGNING.md`.
  Current release artefacts are debug-signed QA candidates.
- iOS builds require macOS/Xcode — unavailable here; Android is first.
- Known machine gotchas (Gradle IPv6 timeout, Kotlin incremental cache) are
  documented in `docs/ENVIRONMENT_REPORT.md`.

## Getting started

Flutter 3.50.3 lives at `C:\src\flutter` on this machine (not on PATH).
From the project root on Windows:

```bat
C:\src\flutter\bin\flutter.bat pub get
C:\src\flutter\bin\flutter.bat analyze
C:\src\flutter\bin\flutter.bat test
C:\src\flutter\bin\flutter.bat run
```

If a Gradle download ever times out, prefix builds with
`set JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true&&` (see environment report).
