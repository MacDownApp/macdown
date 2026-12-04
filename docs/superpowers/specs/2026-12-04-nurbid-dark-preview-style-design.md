# Nurbid Dark Preview Stylesheet — Design

**Date:** 2026-12-04  
**Status:** Approved for implementation planning  
**Scope:** Preview pane CSS only

## Goal

Add a MacDown HTML preview stylesheet named **Nurbid Dark** that keeps GitHub2’s typography and structure, uses a modern dark palette with WCAG AA–level contrast, and keeps wide tables inside the viewport with equal left/right padding.

## Non-goals

- No Objective-C / preference / default-style changes
- No editor `.style` theme changes
- No system appearance auto-switching
- No modifications to existing `GitHub2.css` or other bundled styles

## Approach

Deliver a **new CSS file only**:

`MacDown/Resources/Styles/Nurbid Dark.css`

Users select it via **Preferences → Rendering** (stylesheet popup). MacDown already discovers `.css` files in the Styles directory; bundling the file in `Resources/Styles` is enough for a built app. For local testing without rebuild, the same file can be copied to `~/Library/Application Support/MacDown/Styles/`.

## Visual design

Base structure on `GitHub2.css` (fonts, heading sizes, list indent, spacing rhythm). Remap colors to a GitHub Dark–style palette:

| Role | Value |
|------|--------|
| Page background | `#0d1117` |
| Body / heading text | `#e6edf3` |
| Muted text (h6, blockquotes) | `#8b949e` |
| Links | `#58a6ff` |
| Borders / HR / table lines | `#30363d` |
| Code / pre / striped surfaces | `#161b22` |
| Inline code | text `#e6edf3` on `#161b22` |
| Table rows | odd `#0d1117`, even `#161b22` |
| Kbd | dark surface + light label (not a light chip on dark) |

Contrast target: body and interactive text meet **WCAG AA** (≥4.5:1 normal text) against `#0d1117` / `#161b22` as applicable.

## Layout & tables

- Body padding: **`16px`** on all sides (GitHub2 uses `30px`)
- **Remove** GitHub2’s `@media (min-width: 914px) { body { width: 854px; margin: 0 auto; } }` so content stays fluid and left/right padding remain visually equal
- Images: keep `max-width: 100%`
- Tables (shrink/wrap — no dedicated horizontal table scroll):
  - `width: 100%`
  - `max-width: 100%`
  - `table-layout: fixed`
  - Cell content: `overflow-wrap: anywhere` / `word-wrap: break-word`
- `pre` / long code: keep `overflow: auto` (scroll for unbroken code lines only)

## Implementation notes

1. Copy `GitHub2.css` → `Nurbid Dark.css`
2. Apply color remaps and kbd restyle
3. Apply padding / fluid width / table wrap rules
4. Confirm packaging: `Resources/Styles` is an Xcode **folder** reference, so a new `.css` there is picked up on build without `pbxproj` edits. (Ignore the “Transpile Styles” phase — it only generates `GitHub-2020.css` from Sass.)
5. Manual check in preview: headings, links, code, blockquotes, wide multi-column table, narrow and wide pane sizes

## Success criteria

- **Nurbid Dark** appears in the Rendering stylesheet list and renders a dark GitHub2-like preview
- Wide tables wrap within the content box; left and right padding both visible
- Body text and links remain readable (AA contrast) on the dark background
- No other stylesheets or app code change

## Out of scope follow-ups (explicitly deferred)

- Making Nurbid Dark the default stylesheet
- Syncing preview style with editor theme or macOS appearance
