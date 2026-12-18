# Jordon Newton website — v0.5 baseline

Open `website.Rproj` in RStudio. Install the R package `yaml` once (`install.packages("yaml")`), then run `quarto render` and `quarto preview` in the Terminal. Stop preview with Ctrl+C. The pre-render script runs automatically. Use a UTF-8 locale.

## Editing content
- `index.qmd`: homepage prose; `about.qmd`: biography. Preserve the generated BEGIN/END markers and the page-specific About title styling.
- `components/_professional-links.qmd`: shared professional icons and URLs.
- `_timeline.yml`: timeline entries, descriptions and links.
- `_featured.yml`: project folder names and rotation interval in milliseconds.
- `_coauthors.yml`: name-to-URL directory; null means no link.
- `files/CV.pdf`: replace with the public CV, keeping the filename.
- `teaching/index.qmd`: public placeholder; templates are in `teaching/_course-templates/`.

## Research
Each `research/<slug>/index.qmd` has YAML metadata. Set `stage` to `publication`, `working-paper`, or `in-progress`. Working paper status is `Working Paper` or `Under Review`. Publications use `publication-venue`, `year`, and `doi` (bare DOI). Never use the reserved `journal` key. Optional `abstract` and `featured-summary` accept multiline YAML strings (`|`). Optional `materials` is a list of `label` and `url` pairs. Put local materials in the project folder and ensure they are copied into `_site` (add explicit project resources if needed). Edit the metadata, not the generated listings between markers. Render after changes.

The uploaded baseline contains nine research projects. Raising the Bar is absent; confirm whether to restore it before publishing. No content was invented or restored in this baseline.

## Version control and deployment
The workflow installs Quarto, R and yaml before rendering. It is not yet tested on GitHub. Create a repository only after reviewing public content and checking the local render. Enable GitHub Actions as the Pages source. Keep the current Google Sites domain live until the hosted test passes. No DNS changes have been made.

## Design
`styles/light.scss` and `styles/dark.scss` define palettes; `styles/components.css` and `styles/v04.css` define layout. The portrait is `images/headshot.webp`. Preserve the confirmed About flex layout. Generated output and caches are excluded from this source archive.
