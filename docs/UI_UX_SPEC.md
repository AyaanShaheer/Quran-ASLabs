# UI/UX Specification

**Status:** planned (Milestone 0). Design tokens in `docs/DESIGN_SYSTEM.md`;
navigation and screens below are the Milestone 1 shell contract.

## Navigation

Five-section bottom bar (custom Material 3): **Home · Quran · Hadith · Saved ·
More**. Restrained transitions, clear icons + labels, state (scroll/tab)
preserved per section, Android back behaviour and iOS conventions respected.
Deep links target reading positions (surah/ayah, hadith reference), never
content copies.

## Screens

### Home (dashboard)
Greeting → Continue Reading card (surah, ayah, position, one-tap resume to the
exact ayah) → My Quran Journey (explicit-read count, daily goal ring/bar,
saved-verse count, completed juz when derivable) → Featured Ayah → Featured
Hadith (only approved records; otherwise the card is omitted, not filled with
text) → quick actions (Read Quran, Browse Hadith, Bookmarks, Search, Continue
listening) → recent activity. Every number derives from local records; with no
data yet, show the intentional empty state ("Begin with Al-Fatihah" style CTA
once the Quran dataset is verified — until then, "content awaiting verified
dataset" state; see `CONTENT_SOURCES.md`).

### Quran
- **Surah list:** number, Arabic name, transliteration, English name, ayah
  count, Meccan/Medinan badge when sourced; search field; numbered order
  (alphabetical optional). Juz browser (30) with verified boundaries.
- **Reader (flagship):** surah header, ayah blocks (Arabic primary, translation
  secondary per setting, reference chip `2:255` style), per-ayah actions
  (bookmark, share, note, play). Controls: font-size sliders (Arabic &
  translation independently), theme (light/dark/warm parchment), Arabic-only
  toggle, translation selector, mark-read. No decoration behind scripture text;
  generous line-height for diacritics; works on small phones and tablets.
- **Share card:** Arabic + translation + surah/ayah + translator attribution,
  rendered as an image/text share; attribution is never removable.

### Hadith
Collection list → books → chapters → narration list → detail. Detail shows
Arabic (when available), translation, full reference, edition/translator, and a
grading block that distinguishes collection classification from per-scholar
gradings (scholar + source each). Missing grading ⇒ *"Grading information
unavailable."* Search + filter by recorded metadata only.

### Search
One entry from Home/Quran/Hadith: tabs or scope chips (Quran/Hadith, language,
collection), deterministic results with references, match highlighting on
copies, empty/no-results states, offline always.

### Saved
Tabs: Quran bookmarks · Hadith bookmarks · History · Notes. Swipe/button
remove, tap navigates to exact position. Polished empty states.

### More / Settings
Language, theme, Arabic typography size, translation, reciter, reading
preferences, daily goal, **Content sources & licences**, Privacy policy,
Report content error, About, Version. Sources screen lists every dataset with
edition + attribution (mirrors `docs/CONTENT_SOURCES.md` manifest data).

## Cross-cutting UX

- RTL (Urdu/Arabic-script UI) and LTR both first-class: mirrored layouts,
  correct punctuation/bidi, no clipped diacritics. Arabic scripture always
  rendered RTL regardless of UI language.
- Accessibility: semantic labels, ≥48dp targets, contrast-checked tokens,
  dynamic text sizes respected outside the reader's own controls, screen-reader
  order matches visual order.
- Motion: short, calm fades/slides; respects reduced-motion settings.
- Empty states are designed screens (icon, honest copy, one CTA), never blank lists.
