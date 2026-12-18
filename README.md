# Quran & Sunnah Companion

A free, offline-first, privacy-respecting Flutter application for reading the
Quran (Arabic + licensed translations), exploring authentic Hadith collections,
searching, bookmarking, and tracking explicit reading progress.

> > **Status: Prototype stoppoint published (Milestones 0–8 complete).**
> Verified end-to-end on an Android emulator; 74/74 tests pass. Release
> signing is wired for an owner-held keystore — current downloadable APK
> is a debug-signed prototype build (see signing note below).
>
> **Milestone 8 additions (from phone testing):** home dashboard with
> Hadith of the Day (dated pick, Arabic + translation), on-device prayer
> times with next-prayer countdown and calculation-method/madhab choice,
> live Qibla compass dial, “My Quran journey” moved into the Quran section,
> lazy-built reader list (smooth scrolling in long surahs), and a
> “Selected Hadiths” section (2,328 narrations, English/Urdu, verbatim
> from HadeethEnc.com, credited on every screen).
>
> **Milestone 9 in progress (one feature at a time):** UI done — falling
> stars animation (twinkling stars + shooting stars with gold trails over
> an emerald-to-gold wash; static with reduced motion). Sahih al-Bukhari /
> Sahih Muslim collections removed from the app by product decision
> (Arabic-only; Selected Hadiths EN/UR remain — collections can return
> when a licensed translation source is obtained). New **Duas** section:
> 26 Quranic supplications grouped by topic (Marriage & Family, Success &
> Ease, Sleep & Night, Forgiveness, Provision, Peace & Relief, Guidance,
> For Parents), each with Arabic, translation and exact Quran reference.
> Dashboard (graphs/reflection) is next.

## Download the Android APK (prototype)

**Direct install link:**
https://github.com/AyaanShaheer/Quran-ASLabs/releases/download/v1.0.0-prototype.1/Quran-Sunnah-Companion-v1.0.0-prototype.apk

Open that link on your Android phone, download the file, then tap it and
choose **Install** (allow installs from your browser if prompted). All
releases: https://github.com/AyaanShaheer/Quran-ASLabs/releases

- SHA-256 (prototype APK, 70.9 MB): `b3e98082dbb7266046de4cae99b9ce034b978170685b710c54fdd2d8a475fe49`
- ⚠️ This prototype is signed with a debug certificate for testing. A
  future properly-signed release will require uninstalling it first
  (different signature). Details: `docs/releases/1.0.0.md`.
- First launch shows “Preparing your library…” while the bundled Quran
  and Hadith datasets are imported on-device — please wait for it.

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
