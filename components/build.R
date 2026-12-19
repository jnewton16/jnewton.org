if (!requireNamespace('yaml', quietly=TRUE)) stop('Install yaml first: install.packages("yaml")')
if (!file.exists('_quarto.yml')) stop('Run from website root')
read <- function(p) yaml::yaml.load(paste(readLines(p, encoding="UTF-8", warn=FALSE), collapse="\n"))
val <- function(x) if(is.null(x)) '' else paste(x,collapse=' ')
esc <- function(x) { x<-val(x); for (i in seq_along(c('&','<','>','"'))) x<-gsub(c('&','<','>','"')[i],c('&amp;','&lt;','&gt;','&quot;')[i],x,fixed=TRUE);x }
link <- function(label,url) sprintf('<a href="%s">%s</a>',esc(url),esc(label))
para <- function(x) paste0('<p>',gsub('\n','<br>',esc(x),fixed=TRUE),'</p>')
co <- read('_coauthors.yml'); feat <- read('_featured.yml'); timeline <- read('_timeline.yml')
paths <- Sys.glob('research/*/index.qmd'); paths <- paths[!grepl('/earmarks/',paths,fixed=TRUE)]
projects <- lapply(paths,function(p){x<-readLines(p,warn=FALSE,encoding="UTF-8");end<-which(x=='---')[2];m<-yaml::yaml.load(paste(x[2:(end-1)],collapse='\n'));m$slug<-basename(dirname(p));m})
names(projects)<-vapply(projects,function(m)m$slug,'')
order <- c('short-haul-moves','maybe-later','raising-the-bar','here-today','bounded-choices','administering-accountability','metro-to-metro','reconstruction','urban-rural-divide','complexity-and-voter-behavior')
projects<-projects[c(intersect(order,names(projects)),setdiff(names(projects),order))]
authors <- function(m){a<-m$author;if(length(a)==1 && is.character(a))a<-trimws(strsplit(a,',')[[1]]);a<-sub('^and ','',unlist(a));paste(vapply(a,function(n)if(n=='Jordon Newton')paste0('<strong>',esc(n),'</strong>') else if(nzchar(val(co[[n]])))link(n,co[[n]]) else esc(n),''),collapse=', ')}
venue <- function(m) if(identical(m$stage,'publication'))paste0(val(m[['publication-venue']]),' · ',val(m$year)) else if(identical(m$stage,'working-paper'))val(m$status) else ''
materials <- materials <- function(m, prefix='') {
  out <- character(0)
  
  if (!identical(m$stage, 'in-progress')) {
    out <- c(out, link('Project details',
                       paste0(prefix, m$slug, '/index.html')))
  }
  
  if (nzchar(val(m$doi))) {
    out <- c(out, link('Journal article',
                       paste0('https://doi.org/', m$doi)))
  }
  
  for (item in m$materials) {
    u <- val(item$url)
    if (!grepl('^https?://', u)) {
      u <- paste0(prefix, m$slug, '/', u)
    }
    out <- c(out, link(item$label, u))
  }
  
  paste(out, collapse=' <span aria-hidden="true">·</span> ')
}
entry <- entry <- function(m) {
  
  paper_title <- if (identical(m$stage, 'in-progress')) {
    esc(m$title)
  } else {
    link(m$title, paste0(m$slug, '/index.html'))
  }
  
  ab <- if (nzchar(val(m$abstract))) {
    paste0(
      '<details class="research-abstract">',
      '<summary>Abstract</summary>',
      para(m$abstract),
      '</details>'
    )
  } else ''
  
  actions <- materials(m)
  
  paste0(
    '<article class="research-entry">',
    
    if (nzchar(venue(m))) {
      paste0('<div class="eyebrow">',
             esc(venue(m)), '</div>')
    },
    
    '<h3>', paper_title, '</h3>',
    
    '<p class="research-authors">',
    authors(m), '</p>',
    
    if (nzchar(actions)) {
      paste0('<div class="research-actions">',
             actions, '</div>')
    },
    
    ab,
    '</article>'
  )
}
sections<-c('publication'='Publications','working-paper'='Working Papers','in-progress'='Research in Progress')
research<-paste(vapply(names(sections),function(s){
  items<-Filter(function(m)identical(m$stage,s),projects)
  paste0('<details class="research-group" open><summary class="research-group-heading"><span class="research-group-title">',esc(sections[[s]]),'</span><span class="research-count">',length(items),' ',if(length(items)==1)'paper' else 'papers','</span></summary><div class="research-group-body">',paste(vapply(items,entry,''),collapse='\n'),'</div></details>')
},''),collapse='\n')
selected<-lapply(feat$projects,function(s){if(is.null(projects[[s]]))stop('Unknown featured project: ',s);projects[[s]]})
slides<-vapply(selected,function(m)paste0('<article class="featured-slide"><div class="eyebrow">',esc(venue(m)),'</div><h3>',link(m$title,paste0('research/',m$slug,'/index.html')),'</h3><p>',authors(m),'</p>',if(nzchar(val(m[['featured-summary']])))para(m[['featured-summary']]),'<div class="research-actions">',materials(m,'research/'),'</div></article>'),'')
controls<-paste0('<div class="carousel-controls" hidden><button type="button" data-prev aria-label="Previous project">&#8592;</button>',paste(sprintf('<button type="button" data-slide="%s" aria-label="Project %s">%s</button>',seq_along(slides)-1,seq_along(slides),seq_along(slides)),collapse=''),'<button type="button" data-next aria-label="Next project">&#8594;</button><button type="button" data-pause>Pause rotation</button></div>')
featured<-paste0('<section class="featured-carousel" aria-label="Featured research" aria-live="off" data-interval="',as.integer(feat$interval), '">',paste(slides,collapse='\n'),controls,'</section><script>',paste(readLines('components/carousel.js'),collapse='\n'),'</script>')
timelinehtml<-paste0('<aside class="timeline-panel"><h2>Academic &amp; Professional History</h2><p>Select an entry to learn more.</p>',paste(vapply(timeline,function(e)paste0('<details class="timeline-entry"><summary><span class="eyebrow">',esc(e$period),'</span><strong>',esc(e$institution),'</strong><span>',esc(e$position),'</span></summary>',para(e$description),paste(vapply(e$links,function(l)paste0('<p>',link(l$label,l$url),'</p>'),''),collapse=''),'</details>'),''),collapse='\n'),'</aside>')
replace <- function(path,key,html){x<-readLines(path,warn=FALSE,encoding="UTF-8");a<-which(x==paste0('<!-- BEGIN ',key,' -->'));b<-which(x==paste0('<!-- END ',key,' -->'));if(length(a)!=1||length(b)!=1||a>=b)stop('Missing markers: ',path);out<-c(x[seq_len(a)],'', '```{=html}',html,'```','',x[b:length(x)]);out<-strsplit(paste(out,collapse="\n"),"\n",fixed=TRUE)[[1]];if(!identical(x,out))writeLines(out,path,useBytes=TRUE)}
replace('index.qmd','FEATURED',featured);replace('about.qmd','TIMELINE',timelinehtml);replace('research/index.qmd','RESEARCH',research)
