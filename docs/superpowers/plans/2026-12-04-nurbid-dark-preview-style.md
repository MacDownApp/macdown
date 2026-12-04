# Nurbid Dark Preview Stylesheet Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a bundled MacDown preview stylesheet `Nurbid Dark.css` — GitHub2 structure, dark AA-contrast palette, 16px padding, tables that wrap inside the viewport.

**Architecture:** Single new CSS file under the existing Styles folder reference. No Objective-C changes. MacDown loads whichever stylesheet name is stored in `htmlStyleName`; the Preferences Rendering popup lists `.css` files from Application Support / bundled Styles.

**Tech Stack:** CSS for WebKit preview; MacDown `Resources/Styles` folder reference; design spec at `docs/superpowers/specs/2026-12-04-nurbid-dark-preview-style-design.md`.

## Global Constraints

- File name exactly: `Nurbid Dark.css` (space before Dark; MacDown menu title = filename without extension)
- Path: `MacDown/Resources/Styles/Nurbid Dark.css`
- Do not modify `GitHub2.css` or any other existing stylesheet
- Do not change Objective-C defaults, preferences UI, or editor themes
- Body padding: `16px`
- No fixed `854px` body width media query
- Tables: wrap to fit (`width`/`max-width: 100%`, `table-layout: fixed`, cell `overflow-wrap: anywhere`)
- Palette (AA verified): bg `#0d1117`, text `#e6edf3`, muted `#8b949e`, link `#58a6ff`, border `#30363d`, surface `#161b22`

---

## File map

| File | Responsibility |
|------|----------------|
| Create: `MacDown/Resources/Styles/Nurbid Dark.css` | Full preview stylesheet |
| Reference only: `MacDown/Resources/Styles/GitHub2.css` | Structure/typography source |
| Reference only: `docs/superpowers/specs/2026-12-04-nurbid-dark-preview-style-design.md` | Approved requirements |

---

### Task 1: Add Nurbid Dark stylesheet

**Files:**
- Create: `MacDown/Resources/Styles/Nurbid Dark.css`
- Test: file presence + content checks via shell (no ObjC test harness for CSS)

**Interfaces:**
- Consumes: GitHub2 layout patterns; design palette from spec
- Produces: selectable stylesheet title `Nurbid Dark` in Preferences → Rendering after build/copy

- [ ] **Step 1: Write the stylesheet**

Create `MacDown/Resources/Styles/Nurbid Dark.css` with exactly this content:

```css
body {
  font-family: Helvetica, arial, sans-serif;
  font-size: 14px;
  line-height: 1.6;
  color: #e6edf3;
  background-color: #0d1117;
  padding: 16px;
  box-sizing: border-box;
  max-width: 100%;
}

body > *:first-child {
  margin-top: 0 !important; }
body > *:last-child {
  margin-bottom: 0 !important; }

a {
  color: #58a6ff; }
a.absent {
  color: #ff7b72; }
a.anchor {
  display: block;
  padding-left: 30px;
  margin-left: -30px;
  cursor: pointer;
  position: absolute;
  top: 0;
  left: 0;
  bottom: 0; }

h1, h2, h3, h4, h5, h6 {
  margin: 20px 0 10px;
  padding: 0;
  font-weight: bold;
  -webkit-font-smoothing: antialiased;
  cursor: text;
  position: relative;
  color: #e6edf3; }

h1:hover a.anchor, h2:hover a.anchor, h3:hover a.anchor, h4:hover a.anchor, h5:hover a.anchor, h6:hover a.anchor {
  background: url(data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA09pVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMy1jMDExIDY2LjE0NTY2MSwgMjAxMi8wMi8wNi0xNDo1NjoyNyAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvIiB4bWxuczp4bXBNTT0iaHR0cDovL25zLmFkb2JlLmNvbS94YXAvMS4wL21tLyIgeG1sbnM6c3RSZWY9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9zVHlwZS9SZXNvdXJjZVJlZiMiIHhtcDpDcmVhdG9yVG9vbD0iQWRvYmUgUGhvdG9zaG9wIENTNiAoMTMuMCAyMDEyMDMwNS5tLjQxNSAyMDEyLzAzLzA1OjIxOjAwOjAwKSAgKE1hY2ludG9zaCkiIHhtcE1NOkluc3RhbmNlSUQ9InhtcC5paWQ6OUM2NjlDQjI4ODBGMTFFMTg1ODlEODNERDJBRjUwQTQiIHhtcE1NOkRvY3VtZW50SUQ9InhtcC5kaWQ6OUM2NjlDQjM4ODBGMTFFMTg1ODlEODNERDJBRjUwQTQiPiA8eG1wTU06RGVyaXZlZEZyb20gc3RSZWY6aW5zdGFuY2VJRD0ieG1wLmlpZDo5QzY2OUNCMDg4MEYxMUUxODU4OUQ4M0REMkFGNTBBNCIgc3RSZWY6ZG9jdW1lbnRJRD0ieG1wLmRpZDo5QzY2OUNCMTg4MEYxMUUxODU4OUQ4M0REMkFGNTBBNCIvPiA8L3JkZjpEZXNjcmlwdGlvbj4gPC9yZGY6UkRGPiA8L3g6eG1wbWV0YT4gPD94cGFja2V0IGVuZD0iciI/PsQhXeAAAABfSURBVHjaYvz//z8DJYCRUgMYQAbAMBQIAvEqkBQWXI6sHqwHiwG70TTBxGaiWwjCTGgOUgJiF1J8wMRAIUA34B4Q76HUBelAfJYSA0CuMIEaRP8wGIkGMA54bgQIMACAmkXJi0hKJQAAAABJRU5ErkJggg==) no-repeat 10px center;
  text-decoration: none; }

h1 tt, h1 code {
  font-size: inherit; }

h2 tt, h2 code {
  font-size: inherit; }

h3 tt, h3 code {
  font-size: inherit; }

h4 tt, h4 code {
  font-size: inherit; }

h5 tt, h5 code {
  font-size: inherit; }

h6 tt, h6 code {
  font-size: inherit; }

h1 {
  font-size: 28px; }

h2 {
  font-size: 24px;
  border-bottom: 1px solid #30363d; }

h3 {
  font-size: 18px; }

h4 {
  font-size: 16px; }

h5 {
  font-size: 14px; }

h6 {
  color: #8b949e;
  font-size: 14px; }

p, blockquote, ul, ol, dl, li, table, pre {
  margin: 15px 0; }

hr {
  background: transparent;
  border: 0 none;
  border-bottom: 1px solid #30363d;
  color: #30363d;
  height: 0;
  padding: 0;
  margin: 15px 0;
}

body > h2:first-child {
  margin-top: 0;
  padding-top: 0; }
body > h1:first-child {
  margin-top: 0;
  padding-top: 0; }
  body > h1:first-child + h2 {
    margin-top: 0;
    padding-top: 0; }
body > h3:first-child, body > h4:first-child, body > h5:first-child, body > h6:first-child {
  margin-top: 0;
  padding-top: 0; }

a:first-child h1, a:first-child h2, a:first-child h3, a:first-child h4, a:first-child h5, a:first-child h6 {
  margin-top: 0;
  padding-top: 0; }

h1 p, h2 p, h3 p, h4 p, h5 p, h6 p {
  margin-top: 0; }

li p.first {
  display: inline-block; }
li {
  margin: 0; }
ul, ol {
  padding-left: 30px; }

ul :first-child, ol :first-child {
  margin-top: 0; }

dl {
  padding: 0; }
  dl dt {
    font-size: 14px;
    font-weight: bold;
    font-style: italic;
    padding: 0;
    margin: 15px 0 5px; }
    dl dt:first-child {
      padding: 0; }
    dl dt > :first-child {
      margin-top: 0; }
    dl dt > :last-child {
      margin-bottom: 0; }
  dl dd {
    margin: 0 0 15px;
    padding: 0 15px; }
    dl dd > :first-child {
      margin-top: 0; }
    dl dd > :last-child {
      margin-bottom: 0; }

blockquote {
  border-left: 4px solid #30363d;
  padding: 0 15px;
  color: #8b949e; }
  blockquote > :first-child {
    margin-top: 0; }
  blockquote > :last-child {
    margin-bottom: 0; }

table {
  padding: 0;
  border-collapse: collapse;
  width: 100%;
  max-width: 100%;
  table-layout: fixed; }
  table tr {
    border-top: 1px solid #30363d;
    background-color: #0d1117;
    margin: 0;
    padding: 0; }
    table tr:nth-child(2n) {
      background-color: #161b22; }
    table tr th {
      font-weight: bold;
      border: 1px solid #30363d;
      margin: 0;
      padding: 6px 13px;
      overflow-wrap: anywhere;
      word-wrap: break-word; }
    table tr td {
      border: 1px solid #30363d;
      margin: 0;
      padding: 6px 13px;
      overflow-wrap: anywhere;
      word-wrap: break-word; }
    table tr th :first-child, table tr td :first-child {
      margin-top: 0; }
    table tr th :last-child, table tr td :last-child {
      margin-bottom: 0; }

img {
  max-width: 100%; }

span.frame {
  display: block;
  overflow: hidden; }
  span.frame > span {
    border: 1px solid #30363d;
    display: block;
    float: left;
    overflow: hidden;
    margin: 13px 0 0;
    padding: 7px;
    width: auto; }
  span.frame span img {
    display: block;
    float: left; }
  span.frame span span {
    clear: both;
    color: #8b949e;
    display: block;
    padding: 5px 0 0; }
span.align-center {
  display: block;
  overflow: hidden;
  clear: both; }
  span.align-center > span {
    display: block;
    overflow: hidden;
    margin: 13px auto 0;
    text-align: center; }
  span.align-center span img {
    margin: 0 auto;
    text-align: center; }
span.align-right {
  display: block;
  overflow: hidden;
  clear: both; }
  span.align-right > span {
    display: block;
    overflow: hidden;
    margin: 13px 0 0;
    text-align: right; }
  span.align-right span img {
    margin: 0;
    text-align: right; }
span.float-left {
  display: block;
  margin-right: 13px;
  overflow: hidden;
  float: left; }
  span.float-left span {
    margin: 13px 0 0; }
span.float-right {
  display: block;
  margin-left: 13px;
  overflow: hidden;
  float: right; }
  span.float-right > span {
    display: block;
    overflow: hidden;
    margin: 13px auto 0;
    text-align: right; }

code, tt {
  margin: 0 2px;
  padding: 0 5px;
  white-space: nowrap;
  border: 1px solid #30363d;
  background-color: #161b22;
  color: #e6edf3;
  border-radius: 3px; }

pre code {
  margin: 0;
  padding: 0;
  white-space: pre;
  border: none;
  background: transparent; }

.highlight pre {
  background-color: #161b22;
  border: 1px solid #30363d;
  font-size: 13px;
  line-height: 19px;
  overflow: auto;
  padding: 6px 10px;
  border-radius: 3px; }

pre {
  background-color: #161b22;
  border: 1px solid #30363d;
  font-size: 13px;
  line-height: 19px;
  overflow: auto;
  padding: 6px 10px;
  border-radius: 3px; }
  pre code, pre tt {
    background-color: transparent;
    border: none;
    color: #e6edf3; }

sup {
    font-size: 0.83em;
    vertical-align: super;
    line-height: 0;
}

kbd {
  display: inline-block;
  padding: 3px 5px;
  font-size: 11px;
  line-height: 10px;
  color: #e6edf3;
  vertical-align: middle;
  background-color: #161b22;
  border: solid 1px #30363d;
  border-bottom-color: #21262d;
  border-radius: 3px;
  box-shadow: inset 0 -1px 0 #21262d;
}

* {
	-webkit-print-color-adjust: exact;
  box-sizing: border-box;
}
@media print {
	table, pre {
		page-break-inside: avoid;
	}
	pre {
		word-wrap: break-word;
	}
  body {
    padding: 2cm;
  }
}
```

- [ ] **Step 2: Verify file presence and key rules**

Run:

```bash
test -f "MacDown/Resources/Styles/Nurbid Dark.css" && \
rg -n "background-color: #0d1117|padding: 16px|table-layout: fixed|overflow-wrap: anywhere|width: 854px" "MacDown/Resources/Styles/Nurbid Dark.css"
```

Expected:
- File exists
- Matches for `#0d1117`, `padding: 16px`, `table-layout: fixed`, `overflow-wrap: anywhere`
- **No** match for `width: 854px`

Also confirm GitHub2 untouched:

```bash
git diff -- "MacDown/Resources/Styles/GitHub2.css"
```

Expected: empty output

- [ ] **Step 3: Optional live preview without full rebuild**

If a MacDown.app is already installed/running and Application Support Styles are used:

```bash
mkdir -p "$HOME/Library/Application Support/MacDown/Styles"
cp "MacDown/Resources/Styles/Nurbid Dark.css" "$HOME/Library/Application Support/MacDown/Styles/"
```

Then in MacDown: Preferences → Rendering → stylesheet → **Nurbid Dark** → Reveal/reload styles if needed → open a doc with a wide table and confirm dark look, 16px-ish inset both sides, wrapped cells.

If verifying via Xcode build instead: build MacDown from `MacDown.xcworkspace`, launch, select **Nurbid Dark**, same visual checks.

Manual checklist:
- [ ] Dark background / light text / blue links
- [ ] Heading, blockquote, inline code, fenced code look correct
- [ ] Wide markdown table stays inside pane with visible left **and** right padding
- [ ] Narrow preview pane still readable (no right-edge clipping of body text)

- [ ] **Step 4: Commit** (only if the user asked to commit)

```bash
git add "MacDown/Resources/Styles/Nurbid Dark.css" \
  docs/superpowers/specs/2026-12-04-nurbid-dark-preview-style-design.md \
  docs/superpowers/plans/2026-12-04-nurbid-dark-preview-style.md
git commit -m "$(cat <<'EOF'
Add Nurbid Dark preview stylesheet.

GitHub2-based dark CSS with AA contrast, 16px padding, and tables that wrap inside the viewport.
EOF
)"
```

If the user has not requested a commit, skip this step and leave changes unstaged/uncommitted.

---

## Plan self-review

1. **Spec coverage:** New file path/name ✓; GitHub2 structure + dark palette ✓; 16px padding ✓; no fixed width ✓; table wrap ✓; no ObjC/default changes ✓; AA palette ✓; folder packaging note handled by Styles folder reference (no pbxproj task needed) ✓
2. **Placeholders:** None — full CSS inlined
3. **Consistency:** Filename `Nurbid Dark.css` / menu title `Nurbid Dark` aligned with spec
