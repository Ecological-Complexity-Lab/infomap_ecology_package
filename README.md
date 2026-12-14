<!-- 
library(badger)
badger::badge_doi(doi = "10.1111/2041-210X.13569", color = 'orange')
badger::badge_lifecycle(stage = 'stable', color = 'green')
badger::badge_repostatus(status = 'Active')
badger::badge_custom(x = 'devtools installation', y = 'v2.0', color = 'yellow')
-->


<!--
* Make sure Infomap’s basics fits the latest version
* Makes the packages in Installation are the dependencies
* Are installation instructions still correct? Try to follow them
* Examples should be accompanied with figures whenever possioble
-->

[![](https://img.shields.io/badge/doi-10.1111/2041--210X.13569-orange.svg)](https://doi.org/10.1111/2041-210X.13569) [![](https://img.shields.io/badge/lifecycle-stable-green.svg)](https://lifecycle.r-lib.org/articles/stages.html#stable) [![Project Status: Active - The project has reached a stable, usable state and is being actively developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active) [![R-universe](https://img.shields.io/badge/install-R--universe-blue.svg)](https://ecological-complexity-lab.r-universe.dev/infomapecology) ![](https://img.shields.io/badge/version-3.0.0-blue.svg)

## :wave: About

**This repository contains the code for the R package infomapecology.** infomapecology is an R package with functions that prepare monolayer and multilayer networks for analysis with Infomap, run Infomap from within R and parse the results back to R. It is inspired by analysis of ecological networks but is suitable for other areas of research as well.


## :page_facing_up: Paper and citing

Farage, C., D. Edler, A. Eklöf, M. Rosvall, and S. Pilosof. **Identifying flow modules in ecological networks using Infomap**. Methods in Ecology and Evolution. 2021. [DOI:10.1111/2041-210X.13569](https://onlinelibrary.wiley.com/doi/10.1111/2041-210X.13569). Please cite the paper when implementing the guidelines we describe or when using the package, this helps us a lot!


## :green_heart: Acknowledgements

This work was supported by:
* Israel Science Foundation (grant 1281/20) to Shai Pilosof.
* Swedish Research Council (grant no. 2016-00796) to Martin Rosvall.
* Swedish Research Council (grant no. 2016-04919) to Anna Eklof.


## :package: Installation

Install `infomapecology` and its dependencies from R-universe and CRAN:

``` r
install.packages("infomap", repos = c(
  "https://mapequation.r-universe.dev", "https://cloud.r-project.org"))
install.packages("infomapecology", repos = c(
  "https://ecological-complexity-lab.r-universe.dev", "https://cloud.r-project.org"))
```


### Infomap backend change

Version 3.0.0 and later runs Infomap through the official `infomap` R package. The standalone executable and its command-line workflow are no longer supported, and function options and results may differ from earlier versions.

To continue using the standalone-backed version 2.0.3, install it from its GitHub tag:

``` r
install.packages("remotes")
remotes::install_github(
    "Ecological-Complexity-Lab/infomap_ecology_package",
    ref = "v2.0.3"
)
```

Version 2.0.3 still requires a separately installed Infomap executable.


## :globe_with_meridians: Website
Complete instructions for installation and many examples are in [https://infomapecology.ecomplab.com](https://infomapecology.ecomplab.com).
