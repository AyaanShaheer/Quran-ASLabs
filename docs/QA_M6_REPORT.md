# QA Report — Milestone 6 (2026-12-16)

Environment: Pixel_3a_API_34 emulator (x86_64, headless, swiftshader),
release APK (template debug-signed, QA only) + debug APK comparison.
Screenshots from the session were kept locally under `qa/` (gitignored).

## Verified on device

- Fresh install → branded bootstrap splash → Home (first-launch seeding
  measured **18,880 ms** on this emulator; subsequent launches 420 ms —
  seed check only). Desktop-VM import of the same datasets is ~2 s, so
  physical-device first launch is expected to be several times faster
  than the emulator figure.
- Home dashboard with real Continue Reading (position recorded from QA
  reading), journey counts (opened ≠ marked-read), saved count.
- Surah list (114, real metadata), reader (Uthmani Arabic + Saheeh
  translation, chips, per-ayah actions).
- **Audio**: per-ayah play streamed from the Islamic Network CDN,
  auto-advanced 1:1 → 1:2, mini-player (repeat/speed/skip/pause/close),
  last-played persisted across relaunch.
- Bookmark ayah → appears in Saved (Quran tab).
- Hadith collections (7008/5362 counts), collection list with diacritised
  snippets, detail with provenance metadata, pending-translation notice,
  "Grading information unavailable."
- Urdu UI: full RTL mirroring (nav, cards, segmented controls), Home and
  More screens visually correct.
- Airplane mode: reading, navigation and search ("bright" → 2:69, 80:38)
  work fully offline; only streaming/downloads need network (by design).
- System font scale 1.3: search layout scales without clipping.

## Defects found & fixed during QA

| # | Finding | Fix |
|---|---|---|
| 1 | First launch showed only the native splash for the whole import (minutes under debug JIT) | `BootstrapApp` branded splash shown on first frame while seeding runs (`lib/app/bootstrap_app.dart`) + bootstrap widget test |
| 2 | Search-index rebuild inserted ~25k rows one cross-isolate statement at a time (minutes on emulator) | Single `INSERT … SELECT` statements in one transaction (`SearchRepository.rebuildIndex`) |
| 3 | Surah-list title Row overflowed at 2× text scale (360 dp) | Arabic name wrapped in `Flexible` with ellipsis |
| 4 | Ayah header Row (2 chips + 5 buttons) overflowed small widths | Split into chips row + actions row (`AyahBlock`) |
| 5 | Reader header Play/Download Row overflowed at 2× | `Wrap` layout |
| 6 | Theme segmented control wrapped "System" mid-word (EN+UR) | `showSelectedIcon: false` + 13sp labels; verified on device |
| 7 | Hadith pending-translation copy said "text below" (text is above) | Direction-neutral wording (EN+UR) |

Regression coverage: `test/accessibility_test.dart` (360×640 @ 2.0× text
scale across Home/list/reader + tooltip labels) and the bootstrap test in
`test/widget_test.dart`. Full suite: **61/61 passing**, analyze clean.

## Not covered / limitations

- **No physical device** was used (emulator only); performance numbers
  above are emulator figures.
- **iOS untested** — requires macOS/Xcode (unavailable here).
- Audio **download** path exercised only via mock-HTTP unit tests (not a
  real device download), and background-audio modes remain undeclared
  until basic playback is re-verified on hardware.
- Screen-reader (TalkBack) pass not performed beyond semantics/tooltip
  assertions in tests.
