# Markdown Style Gallery

Sample document for reviewing a preview stylesheet in MacDown. Open this file, choose a CSS under Preferences → Rendering, and reload the stylesheet after CSS edits.

Turn on Preferences → Rendering options as needed for syntax highlighting, task lists, math, and TOC.

---

## Headings

# Heading 1
## Heading 2
### Heading 3
#### Heading 4
##### Heading 5
###### Heading 6

## Paragraphs & emphasis

Regular paragraph with a [inline link](https://macdown.uranusjr.com), an <https://example.com> autolink, and email <theme@example.com>.

**Bold**, *italic*, ***bold italic***, ~~strikethrough~~, and `inline code` mixed in a sentence. Press keys like <kbd>⌘</kbd><kbd>S</kbd> for keyboard styling.

> Blockquote with muted text and a left border.
>
> Second paragraph in the same quote, with `code` inside.

---

## Lists

Unordered:

- Alpha
- Bravo
  - Nested one
  - Nested two
- Charlie

Ordered:

1. First
2. Second
   1. Nested A
   2. Nested B
3. Third

Task list (enable **Task list syntax** in Rendering):

- [x] Done item
- [ ] Open item
- [ ] Another open item

Definition-style lines (plain Markdown):

Term  
: Definition that should remain readable against the page background.

---

## Code

Inline: `npm install`, path `/volume1/docker/stacks/example/compose.yml`.

Fenced block (enable **Syntax highlighted code block** + a Prism theme such as Okaidia to compare):

```javascript
function greet(name) {
  // Sample comment
  return `Hello, ${name}!`;
}

console.log(greet("MacDown"));
```

```bash
#!/usr/bin/env bash
set -euo pipefail
echo "long-unbroken-token-$(printf 'x%.0s' {1..80})"
```

---

## Horizontal rule

Above the rule.

---

Below the rule.

## Tables

### Compact

| Feature | Status | Notes |
|---------|--------|-------|
| Page background | OK | Contrast with body text |
| Table header | OK | Distinct from body rows |
| Zebra rows | OK | Alternating row surfaces |
| Links | OK | Readable on page background |

### Wide paths (wrap check)

Config/Storage cells use inline `code` (long tokens should wrap inside the cell, not spill into the next column):

| Project | Config | Storage | Containers |
|---------|--------|---------|------------|
| automation-stack | `/volume1/docker/stacks/automation-stack/compose.yml` | `/volume1/docker/volumes/automation` | homeassistant, mosquitto, zigbee2mqtt, nodered |
| download-stack | `/volume1/docker/stacks/download-stack/compose.yml` | `/volume1/docker/volumes/downloads` | sonarr, radarr, lidarr, sabnzbd, transmission |
| maintenance-stack | `/volume1/docker/stacks/maintenance-stack/compose.yml` | `/volume1/docker/volumes/maintenance` | watchtower, diun, regenerator |
| media-normalizer | `/volume1/docker/stacks/media-normalizer/compose.yml` | `/volume1/docker/volumes/media` | tdarr, unreal-filebot, unreal-mkvtoolnix |
| monitoring-stack | `/volume1/docker/stacks/monitoring-stack/compose.yml` | `/volume1/docker/volumes/monitoring` | grafana, prometheus, loki, alloy |

---

## Images & media

Inline image (remote; needs network):

![MacDown logo](https://macdown.uranusjr.com/static/images/logo-160.png)

Linked image reference style is optional for this review.

---

## Footnotes & misc

Footnote reference.[^note]

[^note]: Footnote body — check contrast on muted surfaces.

Superscript-like HTML if allowed: H<sub>2</sub>O and E=mc<sup>2</sup>.

### Optional: TOC

With **Detect table of contents token** enabled, a `[TOC]` paragraph is replaced by a generated TOC.

[TOC]

### Optional: Math

With **TeX-like math syntax** enabled:

Inline: $$E = mc^2$$

Block:

$$
\int_{0}^{1} x^2 \, dx = \frac{1}{3}
$$

### Optional: Mermaid

With syntax highlighting + **Mermaid** enabled:

```mermaid
graph LR
  A[Editor] --> B[Preview]
  B --> C[Stylesheet]
```

---

## End of sample

If anything looks wrong (contrast, overflow, spacing), note the section heading, adjust the active CSS under Preferences → Rendering, then **Reload** the stylesheet.
