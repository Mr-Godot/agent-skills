# `/visual-html-report`: Visual-First Dark HTML Reports

**Part of [`Mr-Godot/agent-skills`](../../README.md).** Design and build low-density, visual-first dark HTML reports with embedded illustrations, interactive SVG/Canvas diagrams, plain-language cards (10 to 16 words max), side-by-side "Wrong vs Fixed" visuals, folded `<details>` reference drawers, and a subtle clickable `@Mr_Godot` X attribution pill at the bottom.

Designed by [@Mr_Godot](https://x.com/Mr_Godot) to eliminate AI-generated walls of text.

## Quickstart

```bash
# Install the skill from repo root
./install.sh --skill visual-html-report

# Open the live self-contained demo report in your browser
open skills/visual-html-report/examples/demo-architecture-report.html

# Validate any generated report against every style gate
python3 skills/visual-html-report/scripts/validate-report.py \
  skills/visual-html-report/examples/demo-architecture-report.html
```

## What the style gate enforces (`scripts/validate-report.py`)

| # | Gate | Rule |
|---|---|---|
| 1 | Zero text-wall punctuation | `0` em-dashes (`\u2014`), `0` en-dashes (`\u2013`), `0` prose `--` |
| 2 | Visuals required | At least one inline `<svg>` or `<canvas>` diagram |
| 3 | Tables numbered | Every `<table>` begins with `<th>#</th>` |
| 4 | Short scannable lists | Top-level `<ul>`/`<ol>` capped at `<= 5` items |
| 5 | Single-file offline | Zero broken external local CSS or image paths |
| 6 | Attribution footer | Subtle, clickable credit pill linking to `https://x.com/Mr_Godot` |

## Tests

```bash
python3 -m unittest discover -s skills/visual-html-report/tests -v
```
