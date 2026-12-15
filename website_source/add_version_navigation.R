pages <- c(
  "index.html", "installation.html", "about.html", "legacy.html",
  "current_monolayer.html", "current_bipartite.html", "current_hierarchical.html",
  "current_node_attributes.html", "current_flows.html", "current_hypothesis_test.html",
  "current_multilayer.html", "current_relaxation.html", "current_siberia.html",
  "bipartite.html", "monolayer_heirarchical.html", "monolayer_node_attributes.html",
  "flows.html", "hypothesis_test.html", "multilayer_relax_emln.html",
  "multilayer_interlayer_emln.html"
)
script_tag <- '<script src="version-navigation.js"></script>'
file.copy("website_source/version-navigation.js", "docs/version-navigation.js", overwrite = TRUE)
for (page in pages) {
  path <- file.path("docs", page)
  html <- readLines(path, warn = FALSE, encoding = "UTF-8")
  if (startsWith(page, "current_") || page %in% c("index.html", "installation.html", "about.html", "legacy.html")) {
    html <- sub("[[:blank:]]+$", "", html)
  }
  html <- html[!grepl(script_tag, html, fixed = TRUE)]
  body_end <- which(grepl("</body>", html, fixed = TRUE))
  if (length(body_end) != 1L) stop("Expected one closing body tag in ", path)
  html <- append(html, script_tag, after = body_end - 1L)
  writeLines(html, path, useBytes = TRUE)
}