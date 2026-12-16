# *News*

# infomap_ecology_package 3.0.0 (2026-12-16)

## Changes
* Convert Infomap usage to be through the official `infomap` R package; installing a separate standalone Infomap executable is no longer required nor supported.
* **Breaking change:** The Infomap execution API and options changed. The `infomap_executable`, `run_standalone`, and auxiliary-file workflow are no longer supported. Results may differ from earlier versions because the backend and Infomap version changed. This version only supports Infomap version 2.10.0 and above.
* To continue using the standalone backend, install the last standalone-backing release:
	```r
	install.packages("remotes")
	remotes::install_github(
		"Ecological-Complexity-Lab/infomap_ecology_package",
		ref = "v2.0.3")
	```
* Results output now include a reconstructed standalone `call` and the Infomap R package version in `infomap_ver`. Set `return_web_input = TRUE` to also return web-tool `call_args` and `infomap_input` lines.

# infomap_ecology_package 2.0.3 (2025-12-18)

## Bug Fixes
* Fix issue with relax rates - even when there are no interlayer edges.

# infomap_ecology_package 2.0.2 (2025-09-07)

## Bug Fixes
* Fix issue with the intra-layer edges dataframe when running infomap on multilayer networks.

# infomap_ecology_package 2.0.1 (2025-07-28)

## Enhancments
* Adding path flexibility for Infomap standalone file.

## Bug Fixes
* Fix interface issue with emln multilayer object.
* Fix issue with running Infomap on mln with no interlayer edges nor relax.


# infomap_ecology_package 2.0.0 (2023-07-22)

## Enhancments

* Support the split into 2 packages: Integrated the emln package usage into infomap_ecology_package.
* Adding flexibility to download a targeted version of Infomap's standalone file.

# infomap_ecology_package 1.0.0 (2021-02-11)

## Initial Release to GitHub

* Initial Release to GitHub
* Prior to this it was private package
