# 0005 — Design tokens from the Figma file, brand colours from the brief

- **Status:** Accepted
- **Date:** 2026-12-10
- **Deciders:** TaghyeerShahriarToky (Team Lead)

## Context
The Notice 101 Figma file (12 screens: list, opened in place, save-failed rollback, loading, empty,
error — each light + dark) was read with the Plumb MCP server (`plumb_tokens` / `plumb_node`). The
theme in `lib/core/` was still the starter-kit default (blue `#2563EB`, Inter only, `fromSeed`).
Figma and the brief disagree on two colours: Figma's primary is `#00647C` (light) / `#6CD3F7`
(dark) and it has no `#E5484D`; the brief's palette is primary `#0891B2`, surface tint `#E6F6FA`,
ink `#0F2530`, error `#E5484D`.

## Decision
1. **Brand colours follow the brief**: `primary #0891B2` (both modes, `onPrimary` white) and
   `error #E5484D`. Ink and surface tint agree in both sources.
2. **Everything else follows Figma**: neutrals, the full dark palette (background `#0F1416`, card
   `#171C1E`, read card `#0A0F11`, …), type scale, spacing, radii, sizes and the toast shadow.
3. **Contrast shortfall accepted**: white 14px text on `#0891B2`, and `#0891B2` 14px text on white,
   reach about 3.7:1, below WCAG AA (4.5:1) for normal text. Kept as the brief specifies; not mitigated.
4. **Fonts bundled** (OFL, static TTFs in `assets/fonts/`): Lexend 600/700 for headings, Inter for
   body and labels, Noto Sans Bengali 400/600 as `fontFamilyFallback` on every style (Figma's
   "FreeSans" on the বাং toggle was only its Bangla fallback).
5. **Structure**: `core/constants/app_colors.dart` (raw tokens), `app_text_styles.dart` (type scale →
   Material roles + `debugLabel`, `toastAction`), `app_values.dart` (`AppSpacing`, `AppRadius`,
   `AppSizes`, `AppShadows`); `core/theme/app_theme.dart` builds an explicit `ColorScheme` (no
   `fromSeed`) plus component themes; `core/theme/app_palette.dart` is a `ThemeExtension` for the
   Figma roles `ColorScheme` has no slot for, read via `context.palette`.

## Consequences
- **Positive:** screens can be built against named tokens that match Figma for everything but the
  two brand colours; light/dark switch through the theme, not per-widget checks.
- **Negative / trade-offs:** the built app won't match Figma's primary pixel-for-pixel
  (`plumb_verify` will flag primary-coloured nodes); some small primary text is below AA; ~500 KB of
  extra font assets.
- **Follow-ups:** `success` / `info` are not in Figma and keep the kit values.

## Alternatives considered
- **Figma colours everywhere** — rejected by the user: the brief's palette wins.
- **Brief fill + Figma's `#00647C` for small text** (passes AA) — rejected by the user.
- **Keep Inter only** — rejected: headings wouldn't match Figma.
