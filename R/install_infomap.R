#' _Deprecated:_ Installed the standalone Infomap executable
#'
#' This workflow is deprecated. The standalone Infomap backend is no longer 
#' supported in infomapecology 3.0.0 and onward. This function is
#' retained only to provide migration guidance to scripts from earlier versions.
#'
#' @param ... Ignored. The function always stops with migration instructions.
#' @return This function does not return.
#' @export
#'
install_infomap <- function(...) {
  stop(.infomapecology_standalone_message(), call. = FALSE)
}