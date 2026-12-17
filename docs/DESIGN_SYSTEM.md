# Design System

Tokens are defined once in `lib/app/theme/` and consumed via `ThemeData` /
extensions. **No screen hardcodes colours, fonts, or radii.**

## Colour tokens

| Token | Value | Use |
|---|---|---|
| `parchment` (primary bg, light) | `#F2EBDD` | App background, reader warm theme |
| `emerald` (brand) | `#123B30` | Primary actions, headers, selected tab |
| `cream` (secondary surface) | light muted cream (derive from parchment, declared as token at implementation) | Cards, sheets |
| `gold` (accent) | `#AF8950` | Borders, dividers, highlights — restrained |
| `charcoal` (dark bg) | `#202724` | Dark theme background |
| `warmOffWhite` (dark text) | warm off-white (tokenised at implementation) | Dark-theme body text |

On-surface/outline/error tokens derive per Material 3 scheme from the above
and are contrast-checked (body text ≥ 4.5:1) before Milestone 1 exits.

## Typography (selection pending licence + script verification)

Requirements before any font ships: verified Arabic shaping + diacritic
support against the chosen Quran dataset's script, legible Urdu (Nastaliq
considerations + line-height), redistribution licence confirmed and recorded,
independent Arabic/translation size controls in the reader.

- **Arabic/Quranic:** a font verified for the exact dataset orthography
  (candidates to evaluate in Milestone 2/3 — e.g. the font recommended by the
  chosen dataset publisher). *Not selected yet; do not bundle on looks alone.*
- **UI Latin / Urdu:** highly legible families with matching weights; Urdu gets
  extra line-height. *To be selected + licence-checked in Milestone 1.*
- Scale: display/headline/title/body tokens; reader Arabic default large with
  generous height multiplier; all user-adjustable where the PRD requires.

## Shape, spacing, pattern

- Border radius scale (e.g. 12 / 16 / 24) as tokens; cards use the mid token.
- Spacing scale 4/8/12/16/24/32/48; generous margins around scripture.
- Subtle Islamic geometric pattern asset allowed on app chrome/headers only —
  **never behind Quranic/Hadith text.**
- Elevation: tonal surfaces over shadows (Material 3), hairline gold-tinted outlines.

## Components (Milestone 1 deliverables)

`AppScaffold`/shell bar, `SectionCard`, `AyahBlock`, `HadithCard`,
`ReferenceChip`, `ProgressRing` (reading goal), `EmptyState`, `ShareCard`,
settings tiles. Each with light/dark/warm variants and widget tests.

## Iconography & illustration

Line icons (Material Symbols or equivalent licensed set), en-dashed restraint;
illustrations/patterns in `assets/` must be original or licence-verified.
No stock religious imagery is bundled without provenance.
