(() => {
  try {
    if (window.parent === window) return;
    const body = window.parent.document.body;
    const sync = () => { document.documentElement.dataset.siteTheme = body.classList.contains("quarto-dark") ? "dark" : "light"; };
    sync(); new MutationObserver(sync).observe(body, {attributes:true, attributeFilter:["class"]});
  } catch (_) { /* standalone or cross-origin viewer: use native theme */ }
})();
/* Consistent evergreen PDF toolbar */

#toolbarContainer {
  color-scheme: dark;
  --toolbar-bg-color: #233e34;
  --main-color: #eae6da;
  --toolbar-icon-bg-color: #eae6da;
  --toolbar-icon-hover-bg-color: #ffffff;
  --button-hover-color: #426b53;
  --field-color: #eae6da;
  --field-bg-color: #293630;
  --field-border-color: #59685e;
  --separator-color: #59685e;

  background-color: #233e34 !important;
  color: #eae6da !important;
  border-bottom: 3px solid #bc945b;
}

#toolbarContainer .toolbarButton::before {
  background-color: #eae6da !important;
}

#toolbarContainer .toolbarField,
#toolbarContainer select {
  background-color: #293630 !important;
  color: #eae6da !important;
  border-color: #59685e !important;
}

#toolbarContainer .toolbarLabel {
  color: #eae6da !important;
}

#toolbarContainer .toolbarButton:hover {
  background-color: #426b53 !important;
}