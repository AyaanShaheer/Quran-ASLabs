# Testing Strategy

Every milestone ships tests; a milestone does not exit with failing or
unrun tests. Claims in milestone reports must come from actual runs.

## Layers

| Layer | Tool | What it covers |
|---|---|---|
| Unit | `flutter_test` | Surah/ayah lookups, juz navigation, bookmarks, explicit-read progress math, search ranking/normalisation, hadith reference preservation, verification rules, settings persistence |
| Database | Drift tests (temp/in-memory SQLite) | Migrations v1→n, FK enforcement, unique constraints, offline queries, FTS5 + fallback parity |
| Widget | `flutter_test` | Dashboard states (empty/populated), reader controls, hadith detail grading block, nav shell, theme + language switching EN/UR incl. RTL |
| Integration | `integration_test` | Launch → resume reading; bookmark ayah; search verse; open hadith; switch translation; airplane-mode flows |
| Content | `tool/` verifier + fixtures | Manifest reconciliation, duplicate detection, attribution presence (`CONTENT_VERIFICATION.md`). Fixtures are structural only — no scripture text |

## Rules

- Golden/structural widget tests for design-system components (Milestone 1+).
- Accessibility checks: semantics labels present, text-scaling overflow cases,
  contrast tokens asserted where feasible.
- Platform: Android verified first on a real device (preferred given 5.8 GB RAM
  host); emulator secondary. iOS tested on macOS/Xcode when available.
- CI (future, owner-approved): `flutter analyze`, `flutter test`, verifier on
  manifested datasets. No CI is configured yet — widget/DB tests in Milestone 1
  template must pass locally first.

## Milestone gates

M1: analyze + widget tests green · M2: DB + verifier tests green ·
M3: reader/search/progress integration green · M4: hadith reference/grading tests ·
M5: audio subsystem tests (mocked player) · M6: full QA pass incl. offline + a11y ·
M7: release checklist (`DISTRIBUTION.md`).
