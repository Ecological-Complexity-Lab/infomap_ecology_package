#' Check if the Infomap R package is installed.
#'
#' Checks whether the official \code{infomap} R package is available.
#'
#' @param ... Deprecated standalone executable arguments. Supplying them gives
#'   migration instructions.
#' @return TRUE when the \code{infomap} R package is available; otherwise FALSE.
#'
#' @examples
#' check_infomap()
#'
#' @details The \code{x} executable-path argument from versions before 3.0.0 is
#'   no longer supported. was used when stanalone Infomap was used. 
#'   The \code{infomap} R package is now the only supported interface to Infomap in R. 
#'   If you wish to use the standalone Infomap executable, please migrate to the \code{infomap} R package, 
#'   or use the last version of \code{infomapecology} that supported the standalone executable (v2.0.3).
#'
#' @export

check_infomap <- function(...) {
  arguments <- list(...)
  if (length(arguments)) stop(.infomapecology_standalone_message(), call. = FALSE)
  requireNamespace('infomap', quietly=TRUE)
}
