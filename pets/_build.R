# Run from the Website project root. Only the pet page is generated.
# Rscript pets/_build.R --preview also refreshes the standalone preview.
if (!requireNamespace('yaml', quietly = TRUE)) stop('Install yaml: install.packages("yaml")')
if (!file.exists('pets/_pets.yml')) stop('Run from the folder containing pets/')
read_utf8 <- function(p) paste(readLines(p, encoding = 'UTF-8', warn = FALSE), collapse = '\n')
write_changed <- function(path, text) {
  if (!file.exists(path) || !identical(read_utf8(path), text)) {
    writeLines(enc2utf8(text), path, useBytes = TRUE)
  }
}
text <- function(x) if (is.null(x)) '' else paste(x, collapse = ' ')
esc <- function(x) {
  x <- text(x)
  for (i in seq_along(c('&', '<', '>', '"', "'"))) {
    x <- gsub(c('&', '<', '>', '"', "'")[i], c('&amp;', '&lt;', '&gt;', '&quot;', '&#39;')[i], x, fixed = TRUE)
  }
  x
}
config <- yaml::yaml.load(read_utf8('pets/_pets.yml'))
photos <- yaml::yaml.load(read_utf8('pets/_captions.yml'))
if (!identical(sort(names(config$pets)), sort(names(photos)))) stop('Pet names must match in both YAML files.')
if (!nzchar(text(config$title))) stop('The page title must not be blank.')
role_html <- function(p) {
  role <- esc(p$role); word <- esc(p$emphasis)
  if (nzchar(word)) sub(word, paste0('<strong>', word, '</strong>'), role, fixed = TRUE) else role
}
biography <- function(x) {
  x <- trimws(text(x))
  if (!nzchar(x)) return('')
  paragraphs <- strsplit(x, '\n[[:space:]]*\n')[[1]]
  paste0('<div class="pet-biography">', paste(vapply(paragraphs, function(p) paste0('<p>', esc(p), '</p>'), ''), collapse = '\n'), '</div>')
}
info <- function(label, x, class) {
  if (!length(x) || !nzchar(text(x))) return('')
  paste0('<p class="', class, '"><strong>', esc(label), '</strong><br>', esc(paste(unlist(x), collapse = '; ')), '</p>')
}
figure <- function(pet, file, p) {
  if (!grepl('^[a-zA-Z0-9][a-zA-Z0-9._-]*$', file)) stop('Invalid image filename: ', file)
  src <- paste0('images/', pet, '/', file)
  if (!file.exists(file.path('pets', src))) stop('Missing image: ', src)
  caption <- esc(p$caption)
  alt <- if (nzchar(text(p$alt))) esc(p$alt) else esc(config$pets[[pet]]$name)
  dimensions <- if (!is.null(p$width) && !is.null(p$height)) sprintf(' width="%d" height="%d"', as.integer(p$width), as.integer(p$height)) else ''
  paste0('<figure class="pet-photo', if (identical(p$placement, 'portrait')) ' pet-portrait' else '', '">',
         '<a href="', esc(src), '" data-pet-photo data-caption="', caption, '">',
         '<img src="', esc(src), '" alt="', alt, '"', dimensions, ' loading="lazy" decoding="async"></a>',
         if (nzchar(caption)) paste0('<figcaption>', caption, '</figcaption>') else '', '</figure>')
}
card <- function(pet) {
  if (!grepl('^[a-z0-9-]+$', pet)) stop('Invalid pet ID: ', pet)
  p <- config$pets[[pet]]; items <- photos[[pet]]
  placement <- vapply(items, function(x) text(x$placement), '')
  if (any(!placement %in% c('portrait', 'featured', 'gallery', 'exclude'))) stop('Invalid placement for ', pet)
  if (sum(placement == 'portrait') != 1L) stop('Exactly one portrait required for ', pet)
  figures <- function(group) paste(vapply(names(items)[placement == group], function(f) figure(pet, f, items[[f]]), ''), collapse = '\n')
  featured <- figures('featured'); gallery <- figures('gallery'); n <- sum(placement == 'gallery')
  paste0('<article class="pet-card" id="pet-', pet, '">\n', figures('portrait'), '\n',
         '<div class="pet-bio"><h2>', esc(p$name), '</h2><p class="pet-role">', role_html(p), '</p>', biography(p$biography),
         info('Research interests', p$interests, 'pet-interests'), info('Special skills', p$skills, 'pet-skills'), '</div>\n',
         '<div class="pet-field">',
         if (nzchar(featured)) paste0('<h3>Featured photos</h3><div class="pet-photos">', featured, '</div>') else '',
         if (n) paste0('<details class="pet-more"><summary>More photos <span>(', n, if (n == 1) ' photo' else ' photos', ')</span></summary><div class="pet-photos">', gallery, '</div></details>') else '',
         '</div></article>')
}
jump <- paste(vapply(names(config$pets), function(pet) paste0('<a href="#pet-', pet, '">', esc(config$pets[[pet]]$name), '</a>'), ''), collapse = '')
body <- paste0('<div class="pet-page">\n<header class="pet-intro"><h1>', esc(config$title), '</h1>',
               if (nzchar(trimws(text(config$subtitle)))) paste0('<p class="pet-tagline">', esc(config$subtitle), '</p>') else '',
               '<nav class="pet-jump" aria-label="Meet the pets">', jump, '</nav></header>\n<div class="pet-grid">\n',
               paste(vapply(names(config$pets), card, ''), collapse = '\n'), '\n</div>\n',
               '<footer class="pet-footer"><a href="../about.html">Back to About</a></footer>\n',
               '<dialog class="pet-dialog" aria-label="Photo viewer"><div class="pet-dialog-bar"><button type="button" data-pet-prev aria-label="Previous photograph">&#8592;</button><span data-pet-count aria-live="polite"></span><button type="button" data-pet-next aria-label="Next photograph">&#8594;</button><button type="button" data-pet-close aria-label="Close photo viewer">Close &times;</button></div><img alt=""><p data-pet-caption></p></dialog>\n</div>\n<script>\n', read_utf8('pets/_gallery.js'), '\n</script>')
# Keep the YAML header and raw HTML separate so Quarto does not rearrange the grid.
header <- yaml::as.yaml(list(title = config$title, `page-layout` = 'full', description = 'Meet Mio, Corley, Oscar, and Sylvie.', `include-in-header` = list(text = '<style>#title-block-header { display: none !important; }</style>')))
qmd <- paste0('---\n', header, '---\n\n<!-- Generated by pets/_build.R. Edit _pets.yml and _captions.yml instead. -->\n\n```{=html}\n', body, '\n```')
write_changed('pets/index.qmd', qmd)
if ('--preview' %in% commandArgs(trailingOnly = TRUE)) {
  shell <- strsplit(read_utf8('pets/_preview-template.html'), '<!-- PET CONTENT -->', fixed = TRUE)[[1]]
  if (length(shell) != 2) stop('Invalid preview template')
  preview_body <- sub('<footer class="pet-footer"><a href="../about.html">Back to About</a></footer>', '', body, fixed = TRUE)
  write_changed('pets/PREVIEW.html', paste0(shell[1], preview_body, shell[2]))
}
cat('Pawlitical Science: generated pet page.\n')
