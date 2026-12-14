.infomapecology_standalone_message <- function() {
  paste0(
    "The standalone Infomap backend is no longer supported in infomapecology ",
    "3.0.0. To continue using it, install infomapecology 2.0.3 with ",
    "remotes::install_github('Ecological-Complexity-Lab/infomap_ecology_package', ",
    "ref = 'v2.0.3'). See the package migration notes."
  )
}

.reject_standalone_arguments <- function(arguments) {
  legacy <- intersect(
    names(arguments),
    c("infomap_executable", "run_standalone", "remove_auxilary_files",
      "remove_auxiliary_files")
  )
  if (length(legacy)) {
    stop(.infomapecology_standalone_message(), call. = FALSE)
  }
}

.new_infomap_run <- function(options) {
  options <- options[!vapply(options, is.null, logical(1))]
  do.call(infomap::Infomap, options)
}

.merge_infomap_options <- function(defaults, overrides) {
  options <- c(defaults, overrides)
  options[!duplicated(names(options), fromLast=TRUE)]
}

.run_infomap_links <- function(edges, options, node_names = NULL) {
  infomap <- .new_infomap_run(options)
  infomap$add_links(edges)
  if (!is.null(node_names)) {
    infomap$set_names(node_names)
  }
  infomap$run()
  infomap
}

.infomap_arguments <- function(options) {
  options <- options[!vapply(options, is.null, logical(1))]
  args <- options$args
  opts <- options$opts
  options[c("args", "opts")] <- NULL
  if (is.null(opts)) {
    opts <- do.call(infomap::infomap_options, options)
  } else {
    for (name in names(options)) opts[[name]] <- options[[name]]
  }
  infomap::construct_args(args=args, opts=opts)
}

.infomap_input_lines <- function(edges, section=NULL) {
  if (!nrow(edges)) return(section)
  columns <- lapply(seq_len(ncol(edges)), function(column) {
    values <- as.numeric(edges[[column]])
    if (column == ncol(edges)) sprintf('%.17g', values) else sprintf('%.0f', values)
  })
  rows <- do.call(paste, c(columns, sep=' '))
  unname(c(section, rows))
}

.infomap_command <- function(arguments, filename) {
  paste(c('Infomap', filename, '.', arguments[nzchar(arguments)]), collapse=' ')
}

.infomap_version <- function() {
  paste0("infomap R package ", as.character(utils::packageVersion("infomap")))
}
