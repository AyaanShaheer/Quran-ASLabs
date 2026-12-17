# AGENTS.md — working rules for this repository

These rules bind any coding agent or contributor. They restate the product
owner's master instructions; where they conflict with a one-off request,
stop and ask.

## Hard constraints (never violate)

1. **No AI in the shipped app.** No OpenAI/Gemini/Claude/LLM APIs, no RAG,
   embeddings, vector stores, AI translations, AI tafsir/explanations, or
   predictive religious recommendations. Development tools (e.g. OpenCode)
   are fine; the product must contain none of this.
2. **No fabricated religious content.** Never invent, paraphrase, or
   "complete" Quran verses, translations, or Hadith. Never assign authenticity
   grades. Missing grading ⇒ display *"Grading information unavailable."*
3. **No unlicensed imports.** A dataset enters the repo only after its licence
   and offline-redistribution rights are verified and recorded in
   `docs/CONTENT_LICENSES.md` + a manifest (see `docs/CONTENT_SOURCES.md`).
   If permission is unclear, do not import it.
4. **No dummy/sample Quran or Hadith data.** Screens awaiting verified content
   use clearly-labelled empty states.
5. **No secrets in source control.** No keystores, certificates, provisioning
   profiles, API keys. `.gitignore` must keep them out.
6. **No backend/Firebase/ads/tracking** in v1 without explicit product-owner
   approval.

## Engineering rules

- Feature-first architecture (`lib/features/<feature>/{data,domain,presentation}`),
  presentation → domain → data. Repositories isolate UI from Drift/data sources.
  DI via Riverpod providers only. No gratuitous abstraction.
- Centralised config (`lib/app/configuration/`) for app name/branding; never
  hardcode the product name or colours in screens. Colours/fonts via theme tokens.
- All Drift migrations versioned. Schema per `docs/DATABASE_SCHEMA.md`.
- Search is deterministic local search (FTS5 where available, tested fallback
  otherwise). Normalisation lives only in derived search indexes — never alter
  displayed source text.
- Progress/bookmarks only from explicit user actions; opening a verse ≠ read.
- Dependencies: check maintenance, Flutter/Dart compatibility, Android+iOS
  support, licence before adding. Prefer the standard stack in `README.md`.

## Process rules

- Work **one milestone at a time** (`docs/DEVELOPMENT_ROADMAP.md`). At each
  milestone end: summarise changes, list files, report test results, list
  known limitations, name the next milestone, then **stop for approval**.
- Run `flutter analyze` and relevant tests after meaningful changes; fix
  errors before proceeding. Never claim a build/test passed unless it ran.
- Do not overwrite unrelated files; never remove a working feature without
  justification; keep changes small and reviewable.
- Do not commit/push or create paid/cloud resources unless explicitly asked.
- Docs must match reality: label planned vs implemented honestly.
- iOS builds require macOS/Xcode. Never claim an iOS build from Windows/Linux.
  Never claim an APK exists unless `flutter build apk --release` succeeded.
