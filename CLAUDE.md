# Claude Code Instructions

Project guidance for Claude Code (CLI, IDE, and the GitHub Action). The same conventions apply to GitHub Copilot --- see [`.github/copilot-instructions.md`](.github/copilot-instructions.md), which is the source of truth for style.

## Project context

<!-- In a site made from this template, replace this section with the site's own title, topics, address and place among the lab's sites.
     The template identity check fails until you do. -->

`qwt` (Quarto Website Template) is a template repository for [Quarto](https://quarto.org/) websites maintained by the Morrison Lab.
Downstream repos are created from this template via the GitHub "Use this template" button, so changes here propagate to new books.

Authoritative style guides:

- [UCD-SERG Lab Manual](https://ucd-serg.github.io/lab-manual/) (source: <https://github.com/UCD-SERG/lab-manual>)
- [*Principles of Scientific Writing*](https://morrison-lab.github.io/psw/) (source: <https://github.com/Morrison-Lab/psw>), for prose

## Repository layout

- `index.qmd`, `chapters/`, `appendix-*.qmd` --- Quarto source pages
- `references.qmd` --- standalone reference page; excluded from the default website
  render (`!references.qmd` in `_quarto-website.yml`), so it isn't part of the
  normal site build
- `_quarto.yml`, `_quarto-website.yml` --- Quarto project + website config
- `_extensions/` --- vendored Quarto extensions (including `code-language-labels`, which labels each code block with its language in HTML and revealjs output; vendored from [`d-morrison/code-language-labels`](https://github.com/d-morrison/code-language-labels))
- `tools/install-extensions.py`, `tools/install_extensions/` --- `pre-render` step that fetches `coatless-quarto/custom-callout` at a pinned commit into `_extensions/`;
  the pinned commit has no license file (the AGPL 3.0 came later), so the extension is not vendored, and the formats list its filters by path.
  The sites made from qwt receive these files through their `sync-site-scaffolding.yml`, so this is the one copy to edit
- `tools/racket-engine.R`, `tools/racket-pieces.R`, `tools/racket-eval.rkt`, `chapters/_subfiles/_racket-setup.qmd` --- [the knitr engine that runs `{racket}` chunks](https://github.com/Morrison-Lab/mcs/issues/131).
  qwt ships it but no page here uses it.
  A page with racket chunks includes `_racket-setup.qmd` once, after the macros include
  (the subfile sources `tools/racket-engine.R` and calls `register_racket_engine()` with the path to `tools/racket-eval.rkt` before its first racket chunk), and the site's `.lintr.R` registers the engine name, as mcs's does.
  mcs, ifp, and dsc receive these files through their `sync-site-scaffolding.yml`,
  so [this is the one copy to edit](https://github.com/Morrison-Lab/qwt/issues/257) <!-- check-template-identity: allow: a link to the qwt issue that explains this file -->
- `latex-macros/` --- git submodule for shortcode/macro definitions (see `.gitmodules`)
- `R/`, `man/`, `DESCRIPTION`, `NAMESPACE` --- the project is also a small R package
- `references.bib` --- BibTeX bibliography
- `offwhite.scss`, `theme-picker.html` --- the website's Light / Off-white / Parchment / Dark theme dropdown (`theme-picker.html` builds it, `offwhite.scss` styles the two tinted palettes);
  the choice is saved under `lds-theme` (reading the older `mln-theme` as a fallback), shared with the slides and with the other sites on this origin
- `page-navigation.html` --- HTML include (`format.html.include-after-body`) that adds floating previous/next arrows in the page margins and fixes navbar highlighting now that Home is in the sidebar; vendored from `Morrison-Lab/lbt` (a private repo, so not linked)
- `anchor-landing.html` --- HTML include (`format.html.include-after-body`) that keeps the reader's place while equations and images change the page height
  (the same file as in `Morrison-Lab/lds`).
  It also sends a link to an id that moved to another page on to that page, by looking the id up in `anchor-index.json`
- `anchor-index.py` --- `post-render` step that writes `_site/anchor-index.json`, which page holds each id, for `anchor-landing.html`;
  a site that vendors `anchor-landing.html` needs this step too, or its moved ids are not followed.
  The index also records each cross-referenceable id's number and title, each page's title, and the site's title, for `cross-site-xrefs.lua`.
  Its tests are in `tests/python/` and run in `python-tests.yml`, in this repository only
- `_extensions/Morrison-Lab/qwx/` --- the lab's shared filters, from [`Morrison-Lab/qwx`](https://github.com/Morrison-Lab/qwx) (do not edit them here;
  fix them in qwx, and `sync-site-scaffolding.yml` brings the fix here).
  `_quarto.yml` lists the extension first, which runs the filters its `_extension.yml` names.
  [Its README](https://github.com/Morrison-Lab/qwx#usage) describes each one and the setting that turns it off.
  Four matter most when you edit this template:
  - `cross-site-xrefs.lua` turns `@mcs:def-function`, a label on another lab notes site, into a link to the page of that site that holds it, labeled "Definition 1 in Functions (Math for Computer Science)";
    it fetches that site's `anchor-index.json` at render time and caches it in `.quarto/cross-site-xrefs/`.
    When the named site lacks the id and exactly one site in its `fallback-sites` list holds it, it links there and warns with the prefix to write instead;
    when several hold it, the id is ambiguous: a citation stays unresolved, and a `[text](@site:id)` link points at the named site
  - `cross-page-refs.lua` turns `@def-foo` into a link to the page of this site that defines it, which Quarto's own cross-references cannot do across website pages;
    a site that includes subfiles from another lab site's submodule lists those submodules under `cross-page-refs: fallbacks:`
  - `a11y.lua` (with `a11y.css` and `a11y.js`) fixes [the accessibility problems of the rendered HTML that csci201#203 lists](https://github.com/Morrison-Lab/csci201/issues/203)
  - `handout-numbers.lua` numbers theorems, definitions, algorithms, and the like through a whole PDF handout, as the web page does,
    so `_quarto.yml` needs no numbering lines of its own

  The PDF format lists `label-first.lua` by path, at `post-render`.
  It moves the `\label` of each remark or solution to just after its title, so a callout box split across pages cannot drop it
- `_extensions/Morrison-Lab/div-anchors/` --- the links to copy on theorems, proofs, figures, tables, listings, callouts, and level-1 sections, from [`Morrison-Lab/div-anchors`](https://github.com/Morrison-Lab/div-anchors)
  (do not edit it here; fix it there and run `quarto update Morrison-Lab/div-anchors`)
- `topic-neighborhoods.lua` --- filter that puts "how this page connects" Mermaid diagrams on each page a course's topic map names,
  from a JSON file the course site publishes:
  the topics the page builds on under its title, and the topics that build on it at its end
  (for CSCI 201, `https://morrison-lab.github.io/csci201/topic-neighborhoods.json`, written by csci201's `tools/course_connections.py`);
  a site turns it on by listing it under `filters:` and setting `topic-neighborhoods: url:` in its metadata.
  qwt ships it but does not turn it on;
  a notes site vendors it by listing it in its own `sync-site-scaffolding.yml`
- `div-edit-links.lua`, `div-edit-links.html` --- HTML only: a filter, listed at `pre-ast`, that gives each div living in its own subfile (`_*.qmd`) a pencil link opening that subfile in GitHub's editor, as [qwt#254](https://github.com/Morrison-Lab/qwt/issues/254) asked. <!-- check-template-identity: allow: a link to the qwt issue that explains this file -->
  It maps each id to the subfile whose first div fence holds it, so it relies on one div per subfile;
  the script beside it builds each URL from the page's "Edit this page" link, so a site needs `repo-actions: [edit]`.
  An id two subfiles define, or a subfile in a submodule, gets no link, and `div-edit-links: false` turns a page's links off
- `tabset-code-in-tabs.html` --- HTML and revealjs include (`include-after-body`) that moves each folded code cell into the language tab it belongs to, since Quarto hoists a cross-referenced figure's code fold out of its tabset (the same file as in `Morrison-Lab/mds`).
  It also redraws a plotly figure made in Python at the width of its tab or slide when that opens,
  and keeps an htmlwidgets figure, such as an R plotly figure, inside a slide that reveal.js has scaled
- `fit-slide-math.html` --- revealjs include (`include-after-body`) that shrinks a displayed formula wider than its slide,
  because [a slide cuts off whatever runs past its right edge](https://github.com/Morrison-Lab/qwt/issues/273). <!-- check-template-identity: allow: a link to the qwt issue that explains this file -->
  It measures a slide's formulas when the slide is shown, since a hidden slide has no width
- `styles.css` --- website styling; `styles-reveal.scss`, `qwt-reveal-toggle.html` (the same four-theme dropdown for slides), and the `revealjs-*.lua` filters drive the reveal.js slide output
- `assets/`, `images/` --- static image and asset files (site pages, docs, CI/PR screenshots)
- `.github/workflows/` --- CI workflow definitions.
  The workflow `sync-site-scaffolding.yml` updates the `qwx`, `code-language-labels`, and `equation-anchors` extensions.
  It records the commit and the hash of each file in `.github/site-scaffolding.json`.
  Do not edit that record, or the files it lists, by hand
- `.github/scripts/` --- helper scripts used by workflows
- `.github/instructions/` --- path-scoped Copilot rules that attach by file glob (see `.github/copilot-instructions.md`)
- `CONTRIBUTING.md` --- contributor guide
- `_site/`, `_freeze/`, `.quarto/` --- build artifacts (do not edit by hand)

## Style conventions

Mirrors [`.github/copilot-instructions.md`](.github/copilot-instructions.md). Key points:

- **Lists of 3+ items**: use bullet lists rather than comma-separated prose. Always leave a blank line before a markdown bullet list (especially in `.qmd` files).
- **Code chunks**: HTML output folds code by default: `_quarto-website.yml` sets `code-fold: true` (with `code-tools: true`, so readers can show all code at once), as rme does.
  Keep the default when the *output* (plot, table) is the point and the code is incidental.
  Set `#| code-fold: show` on tutorial code, short examples, code that is the main focus, and chunks where the console output is the main content.
- **R style**: respect `.lintr.R`. Run `lintr::lint_dir()` before declaring R changes done.
- **Navigation**: `_quarto-website.yml` defines a docked sidebar,
  because `page-navigation: true` builds its previous/next links from the sidebar.
  Add each new page to both the navbar and the sidebar, in the same order.
  `check-nav-sync.yml` fails a pull request where the two differ, apart from section numbers.
  Keep Home as the first sidebar entry and keep `page-navigation.html` included, which fixes the navbar highlighting that entry would otherwise break (see the README's "Page navigation" section).
- **Output files**: list `html`, `revealjs`, `pdf`, and `docx` in each page's front matter,
  and give the last three an `output-file`, as in `chapters/chapter1.qmd`.
  Without a name of its own, the slide deck is written over the page's HTML.
  `check-format-output-files.yml` fails a pull request that leaves one out.
- **Quarto chunks**: prefer chunk options as YAML-style `#|` directives, not as inline `r, opt = val` arguments.

## Working in this repo

- **Don't edit generated files**: `README.md` is built from `README.Rmd`; `_site/` and `_freeze/` are build outputs.
  After rendering `README.Rmd`, read `git diff README.md`: a Pandoc that differs from the one that built the committed file rewrites every straight quote as a curly one and re-wraps unrelated paragraphs (seen 2026-11-20).
  When it does, keep only the hunks for the section you changed.
- **Local preview**: `quarto preview` (live reload). Full build: `quarto render`. When verifying a single edited page, render just that page (`quarto render <file>.qmd --to html`) rather than the whole site --- the `/render` command is for the full build.
- **Submodules**: `latex-macros/` is the only git submodule (see `.gitmodules`). Run `git submodule update --init --recursive` after cloning.
- **Spell check**: words go in `inst/WORDLIST` (see `.github/workflows/check-spelling.yaml`). Update the wordlist instead of disabling the check.
  Put a new word in its alphabetical place, not at the end:
  [GitHub ignores the file's `merge=union` attribute](https://github.com/Morrison-Lab/qwt/issues/248),
  so two pull requests that add a word at the same place conflict there.
  Merge main into a pull request that conflicts there; git then keeps both words.
  `typos` does not stand in for it: before pushing a README change, run `Rscript -e 'spelling::spell_check_files(c("README.md", "README.Rmd"), ignore = readLines("inst/WORDLIST"))'` (it flagged a possessive that `typos` passed, 2026-11-20).
- **PDF characters**: the PDF build stops at a character that its fonts lack, instead of leaving a blank.
  Quarto then names a `.log` file next to the page, whose "Missing character" line gives the character.
  qwx's `handout-symbols.lua` already maps the common ones, such as ✅, ≤, and the lines of a folder tree.
  For any other, use math, or map the character in the `newunicodechar` lines in `_quarto.yml`.
- **Link check**: tuned in `lychee.toml`; prefer fixing broken links over adding exceptions.
- **Other CI checks**: `check-quarto-website.yml` runs gha's standard suite, which also verifies bibliography DOIs and flags non-standard characters.
  Fix the flagged source rather than relaxing the check.
  `check-lab-content.yml` runs the lab's writing and notation checks (title references, citations, heading siblings, theorem-type divs, local macros, equation labels, number sets and others) on the lines a PR adds.
- **Dependencies**: Dependabot auto-updates the `latex-macros` submodule and GitHub Actions (see `.github/dependabot.yml`); don't bump those by hand unless a PR needs it.

## ai-config plugin

`.claude/settings.json` declares the `Morrison-Lab` marketplace (source:
[`Morrison-Lab/ai-config`](https://github.com/Morrison-Lab/ai-config)) and enables
its `ai-config@Morrison-Lab` plugin, along with the `posit-dev-skills` and `sembr`
marketplaces that qwt carries, matching
[`Morrison-Lab/qbt`](https://github.com/Morrison-Lab/qbt). Declaring is not
installing: a local session still needs `claude plugin install ai-config@Morrison-Lab`
once.
Each site made from qwt starts with a copy of this declaration,
so an omission in qwt ships to every new site without a warning.

## Pull request expectations

- Keep PRs scoped --- bug fixes shouldn't smuggle in refactors.
- Write commit messages and PR descriptions explaining the *why*, not just the *what*.
- Don't bypass CI failures (spell check, link check, lint, bibliography DOIs, non-standard chars) --- fix the underlying issue.
- Don't commit `_site/` or `_freeze/` changes unless that is genuinely the intent of the PR.

## Things to avoid

- Adding new top-level dependencies (R packages, Quarto extensions) without a clear reason;
  a dependency added to qwt lands in every site made from it.
- Reformatting unrelated files.
- Inventing URLs or citations --- only use sources actually present in `references.bib` or explicitly provided.

<!-- ai-config:begin (managed by Morrison-Lab/ai-config scripts/wire-repo-config.py) -->
## Cross-project agent rules (ai-config)

This repository follows the maintainer's cross-project agent rules in
[Morrison-Lab/ai-config](https://github.com/Morrison-Lab/ai-config).
If your harness has not already loaded them (Claude Code loads them through
the ai-config plugin), read
[AGENTS.md](https://github.com/Morrison-Lab/ai-config/blob/main/AGENTS.md)
before starting work, and follow it alongside this file.
This file's own instructions add to those rules, and win only where they are
more specific.
<!-- ai-config:end -->
