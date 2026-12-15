## Run from the repository root with: Rscript website_source/make_site.R
## This rebuilds the current site pages in docs/ and reruns their R analyses.
## Archived legacy tutorial HTML is not rerendered; only its version-navigation
## script is refreshed, preserving the original code and saved results.

if (requireNamespace("pkgload", quietly = TRUE)) {
  pkgload::load_all(".", quiet = TRUE)
} else {
  library(infomapecology)
}

pages <- c(
  "index", "installation", "about", "legacy",
  "current_monolayer", "current_bipartite", "current_hierarchical",
  "current_node_attributes", "current_flows", "current_hypothesis_test",
  "current_multilayer", "current_relaxation", "current_siberia"
)
for (page in pages) {
  message("Rendering ", page)
  rmarkdown::render(file.path("website_source", paste0(page, ".Rmd")),
                    output_dir = "docs", quiet = TRUE)
}
source("website_source/add_version_navigation.R")