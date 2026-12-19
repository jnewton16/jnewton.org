args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop('Usage: Rscript components/install-pdfjs.R /path/to/pdfjs-dist.zip')
if (!file.exists('_quarto.yml')) stop('Run from the website project root.')
if (dir.exists('pdfjs')) stop('pdfjs already exists; back it up outside the project before reinstalling.')
archive <- path.expand(args[1])
entries <- unzip(archive, list=TRUE)$Name
if (any(grepl('(^/|(^|/)\\.\\.(/|$)|^[A-Za-z]:)', entries))) stop('Unsafe archive paths')
if (!all(c('web/viewer.html','build/pdf.mjs','build/pdf.worker.mjs') %in% entries)) stop('Use the official modern PDF.js generic distribution ZIP, not source code.')
tmp <- tempfile('pdfjs-'); dir.create(tmp)
unzip(archive, exdir=tmp)
if (!file.rename(tmp, 'pdfjs')) {
  dir.create('pdfjs'); if (!all(file.copy(list.files(tmp, full.names=TRUE, all.files=TRUE, no..=TRUE), 'pdfjs', recursive=TRUE))) stop('Copy failed')
}
# Optional theme integration: preserve the official viewer and its controls.
writeLines(c(
  ':root[data-site-theme="light"] { --body-bg-color: #e7ece2; --toolbar-bg-color: #f8f6ef; --main-color: #233e34; --toolbar-border-color: #bc945b; }',
  ':root[data-site-theme="dark"] { --body-bg-color: #1c2522; --toolbar-bg-color: #293630; --main-color: #eae6da; --toolbar-border-color: #bc945b; }',
  '#toolbarContainer { border-bottom: 3px solid #bc945b; }'
), 'pdfjs/web/site-theme.css')
writeLines(c(
  '(() => {',
  '  try {',
  '    if (window.parent === window) return;',
  '    const body = window.parent.document.body;',
  '    const sync = () => { document.documentElement.dataset.siteTheme = body.classList.contains("quarto-dark") ? "dark" : "light"; };',
  '    sync(); new MutationObserver(sync).observe(body, {attributes:true, attributeFilter:["class"]});',
  '  } catch (_) { /* standalone or cross-origin viewer: use native theme */ }',
  '})();'
), 'pdfjs/web/site-theme.js')
f <- 'pdfjs/web/viewer.html'; html <- paste(readLines(f, warn=FALSE), collapse='\n')
if (!grepl('</head>', html, fixed=TRUE)) stop('Viewer installed, but theme injection failed: missing head')
html <- sub('</head>', '<link rel="stylesheet" href="site-theme.css">\n<script src="site-theme.js" defer></script>\n</head>', html, fixed=TRUE)
writeLines(html, f, useBytes=TRUE)
message('PDF.js installed. Add pdfjs/** to project resources and render.')
