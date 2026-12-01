---
name: wolfram-docs
description: Search and read Wolfram Language documentation. Use for finding functions by description, reading function docs/options/examples, browsing guides and tutorials. Triggers: "search Wolfram docs", "find function documentation", "get Wolfram examples", "which Wolfram function".
---

# Wolfram Documentation

Every reference.wolfram.com page has a markdown twin at the same URL with `.html` → `.en.md`.
Fetch it once into the local cache, then use Grep/Read on the file. Only **search** needs a Wolfram kernel.

Paths below are relative to this skill's directory: `C:\Users\sjoerds\.claude\skills\wolfram-docs`.

## 1. Search (needs wolframscript, ~4s)

```bash
wolframscript -file scripts/search.wls "query" [limit=10] [start=1]
```

Queries the locally installed documentation index. Output: `Type | URI | short summary`, one per line.
Types: Symbol, Guide, Tech Note (tutorial/…), Workflow, Workflow Guide, Method (ref/method/…), ResourceFunction.
Use natural-language descriptions ("smooth curve through data points") or function names.

Skip search when you already know the function name: go straight to fetch.

## 2. Fetch (plain curl, cached)

```bash
bash scripts/fetch.sh Plot guide/NeuralNetworks ref/method/NeuralNetwork   # -f to refresh
```

Accepts bare symbol names (→ `ref/`), URIs from search, or full `.html`/`.en.md` URLs. Prints the
cache path of each page (`cache/<uri>.en.md`). Exits non-zero with `FAILED:` for pages with no markdown
version — notably **resource functions** (resources.wolframcloud.com) and some workflow pages; use
WebFetch on the HTML URL for those.

## 3. Read the page

Pages are long (Plot is ~2800 lines, mostly examples). Don't read whole files — locate, then read ranges.

**Structure of a ref page:**
- YAML front matter: `title`, `type`, `summary` (all usage forms), `keywords`, `canonical_url`,
  `related_guides`, `related_functions`, `related_tutorials`
- `# Name` — usage forms
- `## Details and Options` — semantics, option table (`### List of all options`)
- `## Examples (N)` → `### Basic Examples`, `### Scope`, `### Options` (`#### OptionName` each),
  `### Applications`, `### Properties & Relations`, `### Possible Issues`, `### Neat Examples`
- `## See Also`, `## Tech Notes`, `## Related Guides`, `## History`

**Recipes** (Grep tool or shell):

| Want | How |
|---|---|
| Section outline with line numbers | `grep -n '^#' FILE` → then Read with offset/limit |
| Summary / usage | `grep -m1 '^summary:' FILE` |
| Related functions | `sed -n '/^related_functions:/,/^[a-z_]*:/p' FILE` or the `## See Also` section |
| One section | `sed -n '/^### Basic Examples/,/^### /p' FILE` |
| Docs for one option | `sed -n '/^#### PlotRange (/,/^####* /p' FILE` |
| Code inputs only | `grep '^In\[' FILE` (examples are ```` ```wl ```` blocks of `In[n]:= …` / `Out[n]= …`; graphics show as `[image]`) |
| Search across cached pages | Grep over `cache/` |

Links inside pages already point to `.en.md` URLs, so related pages can be passed straight to fetch.sh.

## Notes

- Docs describe the latest online version; the local kernel version may differ (`wolframscript -code '$Version'`).
  To confirm behavior, run code via the `wolfram-eval` skill rather than trusting example outputs (most outputs are `[image]` or abbreviated anyway).
- `cache/` is gitignored and safe to delete.
