# Product Requirements Document (PRD)

**Working name:** Quran & Sunnah Companion (centralised in app configuration;
never hardcoded across the codebase). **Cost:** free, no account, no ads.
**Status:** Milestone 0 specification. Nothing below is implemented yet.

## 1. Goal

Let Muslims read the full Quran with licensed translations, explore Hadith
collections (Sahih al-Bukhari, Sahih Muslim first), search both, listen to
recitation (subject to licensing), bookmark, note, and track explicitly-marked
reading progress — fully offline, with trustworthy provenance on every record.

## 2. Users & principles

- Primary: everyday readers on Android (iOS follows); English + Urdu UI,
  Arabic scripture text.
- Distraction-free, no engagement mechanics, no forced daily notifications.
- Accuracy outranks features: any feature needing unverified content ships as
  infrastructure + honest empty state, never with invented data.

## 3. Functional requirements

### Home dashboard
Greeting; Continue Reading (last surah/ayah + exact resume); My Quran Journey
(explicitly-marked-read ayah count, daily goal, progress, saved verses,
completed juz only where derivable from explicit marks); Featured Ayah and
Featured Hadith **only** from verified, approved-for-featuring records, with
translation attribution; quick actions (Read Quran, Browse Hadith, Bookmarks,
Search, Continue listening); recent activity. All statistics computed from
local records — none fabricated.

### Quran
- All 114 surahs: number, Arabic name, transliteration, English name, ayah
  count, Meccan/Medinan classification when sourced. Search + numbered order.
- Juz navigation (30 juz) from verified boundary metadata.
- Reader: Arabic + selectable translation (EN; UR when licensed), adjustable
  Arabic/translation font sizes, light/dark/warm reading themes, per-ayah
  bookmark/share/notes/audio, verse-by-verse navigation, responsive on small
  and large phones.
- Deterministic local search: surah name, ayah reference, Arabic, translation.
- Bookmarks (ayah / reading position), private local notes, share cards that
  always retain Arabic + translation + reference + attribution.
- Translations stored and attributed separately; none inserted before licence
  review. Future languages via localization architecture.

### Hadith
- Collections → books → chapters → narrations. Phase 1 targets: Sahih
  al-Bukhari, Sahih Muslim (only with verified, redistributable datasets).
  Future: Abu Dawud, Tirmidhi, Nasa'i, Ibn Majah, Riyad as-Salihin.
- Detail: collection, book, chapter, Arabic, translations, reference number,
  numbering scheme, edition, translator, authenticity metadata kept strictly
  separate (collection classification vs per-scholar gradings with scholar +
  source). Unavailable ⇒ *"Grading information unavailable."*
- Search, filter by recorded authenticity metadata only, bookmark, share with
  references, attribution, report-content-error entry point.

### Audio (subject to licensing)
Reciter selection, play/pause, next/previous/repeat ayah, surah playback,
remembered position, offline downloads where licensed. Metadata: reciter,
source, surah/ayah mapping, licence, file/URL. No background playback until
basic playback is proven on Android + iOS.

### Saved & More/Settings
Saved: Quran bookmarks, Hadith bookmarks, reading history, personal notes
(edit/remove; polished empty states; all offline).
Settings: language (EN/UR), theme, Arabic typography, translation choice,
reciter, reading preferences, daily goal, content sources, licences/
attribution, privacy policy, report error, about, app version.

## 4. Non-functional requirements

Offline-first core; no account/ads/analytics/tracking; minimal permissions;
Material 3 + custom design system; RTL/LTR correctness; screen-reader support,
adjustable text, contrast; versioned DB migrations; deterministic content
validation before any dataset enters the production DB.

## 5. MVP definition (Milestone-gated)

Premium home · complete verified Arabic Quran · licensed EN translation
(UR if licensed) · navigation + reader · search · bookmarks · explicit
progress · Bukhari + Muslim with verified datasets · hadith search/bookmarks ·
source/grading metadata · basic audio if licensable · light/dark · offline ·
EN/UR localization. **Any item whose dataset/licence is unavailable is
explicitly deferred, not faked.**

## 6. Out of scope for MVP

Prayer times, Qibla, word-by-word morphology, AI features of any kind,
backend/accounts/sync, in-app updater. Architecture stays extensible for them.
