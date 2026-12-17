# Development Roadmap

One milestone at a time. Each ends with: summary, files changed, test results,
known limitations, next milestone — then **stop for product-owner approval**.

| Milestone | Scope | Exit criteria | Blockers |
|---|---|---|---|
| **0 — Spec + environment** ✅ done | This documentation set; environment inspection; design tokens; architecture; content-sourcing policy | Docs complete; blockers recorded | — (resolved: Flutter 3.50.3 installed) |
| **1 — Flutter foundation + UI shell** ✅ done | `flutter create`; Riverpod, GoRouter, theme/design system; 5-tab shell; Home/Quran/Hadith/Saved/More shells with honest empty states; widget tests | `flutter analyze` clean, 11/11 tests pass, shell navigable EN/UR light/dark, debug APK builds | — |
| **2 — Database + content pipeline** ✅ infra done | Drift schema + versioned migrations; `tool/` import + deterministic verifier; manifests; FTS5/fallback search index | DB tests (schema/FK/unique) + verifier/import/search tests pass (37 total); pipeline rejects bad fixtures, demonstrated via CLI | Verified dataset licences (L-01…L-06) — blocks *real content only*, not infrastructure |
| **3 — Quran reader** ✅ done | Import verified Arabic (Tanzil Uthmani v1.1, CC-BY verbatim) + EN Saheeh International + UR Jalandhry (Tanzil non-commercial terms); surah/juz navigation; reader, bookmarks, notes, explicit progress, search, share cards | 114 surahs/6236 ayahs from manifested dataset; 47/47 tests pass incl. real-dataset integrity + repository/widget reader tests; debug APK contains dataset | Audio (L-04) and featured-content curation remain deferred (tiles disabled/omitted honestly) |
| **4 — Hadith library** ✅ done (Arabic) | Bukhari + Muslim Arabic from Open-Hadith-Data (ODbL/DbCL); flat-sequence browse in source numbering (source has no book structure — none fabricated); detail with separated gradings (none in source ⇒ unavailable shown); search/bookmark/share | 53/53 tests pass incl. real-dataset integrity (7008+5362, sequential refs, clean text) + widget collection→detail flow; debug APK contains dataset | English/Urdu hadith translations remain unverified (L-07) — detail screens state this honestly |
| **5 — Audio + personalisation** ✅ done | just_audio per-ayah playback (play/pause/next/prev/repeat-one/speed), reader mini-player, surah play + user-initiated downloads to device, remembered position, reciter selection (10-reciter generated catalog); warm reading theme, Arabic-only mode, goals/settings polish | 59/59 tests pass incl. catalog integrity, fake-service transitions, mock-HTTP download tests; debug APK builds; foreground only (no background mode until device-verified) | L-04 verified on streaming terms — actual device playback still to be confirmed in M6 QA |
| **6 — QA** ✅ done | Data integrity re-verification, offline pass, accessibility, RTL/device matrix, performance on small phones | `docs/QA_M6_REPORT.md`: emulator (Pixel 3a API 34) end-to-end pass incl. real audio streaming, Urdu RTL, airplane-mode reading/search; 7 defects found & fixed (bootstrap splash, FTS rebuild speed, 2×-scale overflows, segment wrap, copy); 61/61 tests | Physical device + iOS still pending (no hardware/macOS here) |
| **7 — Release engineering** ✅ pipeline ready | Signing runbook (`RELEASE_SIGNING.md`), key.properties wiring w/ debug fallback, website-APK distribution + user install instructions, Play AAB path, iOS prep docs | Release APK (64.7 MB) + AAB (64.4 MB) actually built this session; signer inspected (debug cert = QA only, documented); checksums + candidate notes in `docs/releases/1.0.0.md` | **Owner actions remain:** generate keystore, confirm applicationId domain, initialise git/tag, publish website + privacy URL; macOS for iOS builds |

## Explicitly deferred (post-MVP)

Prayer times, Qibla, word-by-word translation/vocabulary/root exploration,
additional hadith collections beyond Phase 1, advanced audio downloads,
user backup/restore, any backend/sync, any AI feature (permanently excluded).

## Immediate next step

Post-M7 owner actions (nothing here can be automated by an agent without
owner credentials): generate the release keystore and `key.properties`
(`docs/RELEASE_SIGNING.md`), confirm the applicationId domain, initialise
git and tag releases, publish the website APK page + privacy policy,
verify on a physical Android device, and build iOS on macOS/Xcode.
Open content items: Hadith translations (L-07), fonts (L-08), featured
curation. The MVP roadmap (Milestones 0-7) is complete.
