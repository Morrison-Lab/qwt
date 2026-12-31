
<!-- README.md is generated from README.Rmd. Please edit that file -->

# qwt (<u>Q</u>uarto <u>W</u>ebsite <u>T</u>emplate)

<!-- badges: start -->
<!-- badges: end -->

A template repository for creating websites with
[Quarto](https://quarto.org/). This template provides everything you
need to quickly start writing your own website.

## Features

- 🌐 **Website-ready structure** with sample chapters and references
- 🎨 **Customizable themes** supporting light and dark modes
- 🚀 **Automatic deployment** to GitHub Pages via GitHub Actions
- 🔗 **Automated link checking** to ensure all URLs are reachable
- 📄 **Multiple output formats** including HTML, PDF, RevealJS slides,
  and DOCX
- 📑 **Bibliography support** with BibTeX integration
- 🔢 **Automatic numbering** of sections and cross-references
- 💅 **Custom CSS** for styling your website
- 🔍 **PR Preview** with change highlighting for pull requests
- ✅ **Automated checks** including spell checking and linting
- 🤖 **GitHub Copilot integration** with custom setup steps

## Quick Start

### Using this template

1.  Click the "Use this template" button at the top of this repository
2.  Name your new repository and create it
3.  Clone your new repository to your local machine

``` bash
git clone https://github.com/YOUR-USERNAME/YOUR-REPO.git
cd YOUR-REPO
```

### Prerequisites

You need to have [Quarto](https://quarto.org/) installed. Download it
from
[quarto.org/docs/get-started](https://quarto.org/docs/get-started/).

To verify Quarto is installed:

``` bash
quarto --version
```

**Minimum version:** This template uses Quarto's
[`llms-txt`](https://quarto.org/docs/websites/website-llms.html) website
option, which requires **Quarto 1.9.36 or newer** (the version this
template was verified on). Earlier Quarto versions do not recognize
`llms-txt` as a valid `website:` property and will produce a schema
error when rendering.

### Customize your website

A new repository starts with this template's name, links, and
placeholder author.
The **Check template identity** workflow fails until
you replace each of these values:

| Value                                    | File                  | Field                                             |
|------------------------------------------|-----------------------|---------------------------------------------------|
| `Quarto Website Template`                | `_quarto-website.yml` | `website: title`                                  |
| `Quarto Website Template`                | `index.qmd`           | `title`, and the opening sentence                 |
| `Quarto Website Template`                | `DESCRIPTION`         | `Title`                                           |
| `https://morrison-lab.github.io/qwt/`    | `_quarto-website.yml` | `website: site-url`                               |
| `https://github.com/Morrison-Lab/qwt`    | `_quarto-website.yml` | `website: repo-url`, and the navbar GitHub link   |
| `https://github.com/Morrison-Lab/qwt`    | `DESCRIPTION`         | `URL` and `BugReports`                            |
| `Your Name` and `your.email@example.com` | `DESCRIPTION`         | `Authors@R`                                       |
| `Quarto Website Template`                | `CLAUDE.md`           | the "Project context" section                     |

The check ignores letter case, so "Quarto website template" in the
opening sentence of `index.qmd` counts too.

Then make the rest your own:

1.  **Edit `_quarto-website.yml`** to update:

    - Navigation menu items
    - Theme and styling options

2.  **Modify `index.qmd`** to create your website's homepage

3.  **Edit or create pages** (`.qmd` files):

    - Modify files in the `chapters/` directory as needed
    - Create new pages and add them to the navigation menu and the
      sidebar in `_quarto-website.yml`

4.  **Add references** to `references.bib` in BibTeX format

5.  **Customize styling** in `styles.css`

6.  **Edit `.github/workflows/sync-site-scaffolding.yml`**, so that your
    site receives later fixes to the template files that gha lists, such
    as `theme-picker.html`:

    - Name the `notes-site` bundle in place of `quarto-extensions`
    - Delete the `Morrison-Lab/qwt` line of `skip-files`

## Building the website

### Local preview

To preview your website with live reload during development:

``` bash
quarto preview
```

This will open your website in a web browser and automatically refresh
when you make changes.

### Render the website

To render the complete website:

``` bash
quarto render
```

The output will be generated in the `_site/` directory.

### Multiple output formats

This template supports multiple output formats in a single render:

- **Website pages** (`.html`)
- **RevealJS slides** (`-slides.html`)
- **PDF handouts** (`-handout.pdf`)
- **DOCX documents** (`.docx`)

## Publishing to GitHub Pages

This template includes a GitHub Actions workflow
(`.github/workflows/publish.yml`) that automatically builds and
publishes your website to GitHub Pages when you push to the main branch.

### Setup steps:

1.  **Enable GitHub Pages** in your repository:

    - Go to Settings → Pages
    - Under "Build and deployment", set Source to "GitHub Actions"

2.  **Push to main branch**:

    ``` bash
    git add .
    git commit -m "Initial website setup"
    git push origin main
    ```

3.  **Apply branch rulesets** (requires admin access):

    ``` bash
    .github/scripts/apply-rulesets.sh
    ```

    This protects `main` against direct pushes / force-pushes / deletion
    and requires a PR to merge. See `.github/rulesets/README.md` for
    details.

4.  **Wait for the workflow** to complete (check the Actions tab)

5.  **Access your website** at:
    `https://YOUR-USERNAME.github.io/YOUR-REPO/`

## GitHub Actions Workflows

This template includes several automated workflows to enhance your
development experience:

### 🚀 Publish Workflow (`publish.yml`)

Automatically builds and deploys your website to GitHub Pages when you
push to the main branch. It also saves the Quarto freezer (`_freeze`)
and the rendered site for reuse by preview builds.

**Triggers:** Push to main branch, manual dispatch

### 🔍 PR Preview Workflows (`preview.yml`, `preview-deploy.yml`)

`preview.yml` builds the preview read-only and `preview-deploy.yml`
publishes it to `gh-pages` and comments the link.
Both call the shared workflows in
[`Morrison-Lab/gha`](https://github.com/Morrison-Lab/gha), and
`publish.yml` calls its `quarto-publish.yml`.
Previews start working once `preview-deploy.yml` is on `main`.

Creates a preview deployment for pull requests with:

- Change detection and highlighting
- DOCX files with tracked changes
- Visual indicators for modified chapters
- Banner showing what changed in the PR
- Reuse of the Quarto freezer cache with updates saved per PR commit
- A render of only the pages that the pull request can affect;
  the others come from the last publish

**Triggers:** PR opened, reopened, synchronized, closed, labeled, or
unlabeled

A preview renders the HTML pages and the slides.
A change that can affect every page, such as one to `_quarto.yml` or a filter,
renders the whole site.

**Labels:**

- Add `preview:pdf` or `preview:docx` to render the PDF handouts or the
  Word files too
- Add `no-preview-highlights` to disable change highlighting if it's
  glitchy
- Add `clear freezer` to render without restoring the `_freeze` cache (a
  label with this exact name, space included, must exist on the
  repository before it can be applied)

### ✅ Spell Check Workflow (`check-spelling.yaml`)

Runs automated spell checking on pushes and pull requests to maintain
content quality.

**Triggers:** Push to main, pull requests

### 📋 Lint Project Workflow (`lint-project.yaml`)

Checks R code style and quality using the lintr package.

**Triggers:** Push to main/master, pull requests

**Note:** Only runs if your project contains R code.

### 🤖 Copilot Setup Steps (`copilot-setup-steps.yml`)

Configures the GitHub Copilot coding agent's environment for:

- Quarto
- TinyTeX
- Optional GitHub CLI authentication for
  `https://github.com/Morrison-Lab/macros` (via the `MACROS_REPO_PAT`
  repository or organization Actions secret; includes a write permission
  check during setup)

**Triggers:** Workflow dispatch, changes to the setup file

### 🚨 Report Main Failure Workflow (`report-main-failure.yml`)

Files an issue when a workflow fails on `main`,
where no pull request shows the failure,
and closes it once that workflow passes again.
It watches the workflows named in its `workflows:` list,
so add each new workflow that runs on a push to `main` or on a schedule.
`check-links.yml` is not on the list,
since it files its own issue.

**Triggers:** Completion of a listed workflow on main

### ✅ Check Quarto Website Workflow (`check-quarto-website.yml`)

Runs the gha standard check suite for Quarto websites in one job:
junk files, committed secrets, non-standard characters, typos,
YAML, workflow (actionlint and zizmor) and Markdown linting,
orphaned images, typed code output, informal definitions, and
bibliography DOIs.
Four checks keep their own workflows, because the suite cannot pass
the options they use: `check-links.yml`, `check-quarto-links.yml`,
`check-new-line-breaks.yml` and `check-ai-tells.yml`.
Its `.qmd` lint is off, because that lint's defaults (80-column lines, one
top-level heading per file) contradict semantic line breaks and Quarto
page structure.
The secrets and non-standard-character scans now run on every pull
request, not only on pushes to main or on pull requests into main.
See the
[gha documentation](https://github.com/Morrison-Lab/gha#readme)
for the inputs that turn each check off or tune it.

**Triggers:** Push to main, pull requests, weekly schedule, manual dispatch

### 🪪 Check Template Identity Workflow (`check-template-identity.yml`)

Fails in a repository made from this template while its files still hold
the values listed under [Customize your website](#customize-your-website).
In `Morrison-Lab/qwt` itself it passes with a notice.

**Triggers:** Push to main, pull requests, manual dispatch

### 🚦 Annotation Gate (`annotation-gate.yml`)

When any workflow on a commit finishes, re-checks the latest run of every
workflow on that commit and posts one `annotation-gate` check run, which
fails on error, warning or notice annotations even when the job that wrote them
passed.

**Triggers:** Completion of any workflow run, manual dispatch

### 🧩 Check Merge Drops Workflow (`check-merge-drops.yml`)

Fails when a merge commit silently dropped content: lines either side added
since the merge base that appear nowhere in the merged tree, the sign of a
conflict resolved by keeping one side of a whole file.

**Triggers:** Push to main, pull requests, manual dispatch

## Project Structure

    .
    ├── _quarto.yml              # Main configuration file
    ├── _quarto-website.yml      # Website-specific configuration
    ├── index.qmd                # Website homepage
    ├── chapters/                # Chapter files
    │   ├── chapter1.qmd         # Sample chapter 1
    │   └── chapter2.qmd         # Sample chapter 2
    ├── references.qmd           # References page
    ├── references.bib           # BibTeX bibliography
    ├── styles.css               # Custom CSS styles
    ├── page-navigation.html     # Previous/next margin arrows and navbar highlighting
    ├── lychee.toml              # Link checker configuration
    ├── .gitignore              # Git ignore file
    ├── LICENSE                  # Year and copyright holder, in the form DESCRIPTION needs
    ├── LICENSE.md               # MIT License
    ├── README.md               # This file
    ├── latex-macros/           # Git submodule: Morrison-Lab/macros
    └── .github/
        ├── rulesets/            # Branch ruleset definitions
        │   ├── main.json        # Default branch ruleset
        │   └── README.md        # Ruleset documentation
        ├── scripts/             # Scripts for workflows
        │   ├── add-page-banners.py  # Per-page preview banners (gha#1025)
        │   └── apply-rulesets.sh    # Apply branch rulesets to a new repo
        └── workflows/           # GitHub Actions workflows
            ├── publish.yml      # Build and deploy to GitHub Pages
            ├── preview.yml      # PR preview with change highlighting
            ├── preview-deploy.yml  # Publish the PR preview to gh-pages
            ├── check-spelling.yaml  # Spell checking
            ├── lint-project.yaml    # R code linting
            ├── copilot-setup-steps.yml  # GitHub Copilot setup
            ├── check-links.yml  # URL reachability checker workflow
            ├── check-quarto-website.yml  # Standard check suite
            └── report-main-failure.yml  # Issue when a workflow fails on main

## Automated Workflows

This template includes two GitHub Actions workflows:

### Publishing Workflow (`publish.yml`)

Automatically builds and deploys your website to GitHub Pages when you
push to the main branch.

### Link Checker Workflow (`check-links.yml`)

Automatically checks that all URLs in your website are reachable:

- **Runs on**: Push to main, pull requests, weekly schedule (Mondays at
  9:00 UTC), and manual trigger
- **Checks**: All links in `.qmd`, `.md`, and `.html` files
- **Reports**: Workflow fails if broken links are detected. Check the
  workflow logs for details on which links are broken.
- **Configuration**: Customize behavior in `lychee.toml`
- **Manual override**: Add the `links checked by hand` label to a PR to
  skip the automated link check

To manually trigger the link checker:

1.  Go to the Actions tab in your repository
2.  Select "Check Links" workflow
3.  Click "Run workflow"

## Writing Content

Quarto uses markdown with extensions. Here are some quick tips:

### Headings

``` markdown
# Chapter Title
## Section
### Subsection
```

### Code blocks

```` markdown
```python
print("Hello, World!")
```
````

### Math equations

``` markdown
Inline: $E = mc^2$

Display:
$$
\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}
$$
```

### Citations

Reference a citation: `@citationkey`

### Cross-references

Reference figures, tables, and sections using labels:

``` markdown
See @fig-example for details.
```

For more details, see the [Quarto
documentation](https://quarto.org/docs/guide/).

## Customization

### Changing themes

Edit the `format.html.theme` section in `_quarto-website.yml`:

``` yaml
format:
  html:
    theme:
      light: cosmo  # Try: cosmo, flatly, litera, minty, etc.
      dark: darkly  # Try: darkly, cyborg, slate, superhero, etc.
```

### Adding pages

1.  Create a new `.qmd` file (e.g., `chapters/chapter3.qmd`)
2.  Add it to the navigation menu and to the sidebar in
    `_quarto-website.yml`:

``` yaml
website:
  navbar:
    left:
      - text: "Chapters"
        menu:
          - text: "Chapter 1: Introduction"
            href: chapters/chapter1.qmd
          - text: "Chapter 2: Advanced Topics"
            href: chapters/chapter2.qmd
          - text: "Chapter 3: Your New Chapter"
            href: chapters/chapter3.qmd
  sidebar:
    contents:
      - section: "Chapters"
        contents:
          - chapters/chapter1.qmd
          - chapters/chapter2.qmd
          - chapters/chapter3.qmd
```

### Page navigation

`website.page-navigation: true` adds previous and next links at the foot
of each page. Quarto builds those links from the sidebar, not the navbar
([Quarto
docs](https://quarto.org/docs/websites/website-navigation.html#page-navigation)),
so the template defines a docked sidebar in the same order as the
navbar. Keep the two in sync: the sidebar order is the reading order.

The sidebar starts with Home, so the previous/next chain starts at the
home page. Quarto highlights the first navbar link whose target appears
anywhere in the sidebar, so a Home entry in the sidebar would highlight
"Home" in the navbar on every page.

`page-navigation.html`, included under `format.html` with
`include-after-body`, corrects the highlighting: it highlights the
navbar link (or dropdown) for the current page. It also adds floating
previous/next arrows in the page margins. The arrows sit in the space
beside the page text and are hidden on narrow screens and in print.

### Custom CSS

Add your custom styles to `styles.css`. These will override the default
theme styles.

## License

This template is released under the [MIT License](LICENSE.md).
You can use, modify, and distribute it, if copies keep the copyright
notice and the license text.

## Acknowledgments

This template is based on the structure of the [UCD-SERG Lab
Manual](https://github.com/UCD-SERG/lab-manual), which was adapted from
the [Benjamin-Chung Lab
Manual](https://jadebc.github.io/lab-manual/index.html).

## Support

- [Quarto Documentation](https://quarto.org/docs/guide/)
- [Quarto
  Community](https://github.com/quarto-dev/quarto-cli/discussions)
- [GitHub Pages Documentation](https://docs.github.com/en/pages)

## Contributing

Feel free to open issues or submit pull requests to improve this
template!
