#' Run Infomap for monolayer networks with an option to compare to randomized
#' networks
#'
#' Run Infomap for monolayer networks. Returns the value of the map equation (L)
#' and a tibble with modules that includes additional node metadata (if exists).
#' Can also compare L_obs to that obtained from shuffled versions of the
#' network.
#'
#' @note Version 3.0.0 is a breaking change: Infomap now runs through the
#'   official \code{infomap} R package. Earlier standalone-based usage is
#'   available in package version 2.0.3; see the installation and migration
#'   notes.
#'
#' @param x An object of class \code{monolayer} (see package \code{emln} for definition).
#' @param flow_model See details
#'   \href{https://www.mapequation.org/infomap/#ParamsAlgorithm}{here}.
#' @param silent Suppress output from Infomap.
#' @param trials Number of independent Infomap trials.
#' @param two_level Optimize a two-level partition instead of a hierarchy.
#' @param seed Seed value for random number generation.
#' @param ... Named options accepted by \code{infomap::Infomap()} or
#'   \code{infomap::infomap_options()}.
#' @param signif Should a comparison for non-random versions of the network be
#'   performed?
#' @param shuff_method Method to shuffle the network. See details.
#' @param nsim How many shuffled networks to create?
#' @param verbose Show progress notes
#' @param return_web_input If TRUE, include the Infomap web tool arguments and
#'   network input in the result. Defaults to FALSE.
#' 
#' @details This function returns the hierarchical module path in
#'   \code{module_level1}, \code{module_level2}, and subsequent columns. The
#'   \code{levels} column gives the number of module levels for each node.
#'   Results retain the \code{infomap_monolayer} structure, but partitions and
#'   codelengths may differ from earlier versions because the backend and
#'   Infomap version have changed.
#'
#'   If significance is \code{TRUE} then the network will be shuffled according
#'   to \code{shuff_method}. \code{shuff_method} can be either a list of already
#'   shuffled networks, produced for example with \code{shuffle_infomap}, or a
#'   shuffling method from \code{vegan::commsim}. Currently only supports
#'   shuffling for bipartite networks from the vegan package as defined in
#'   \code{vegan::commsim}. If special arguments such as burnin or thinin are
#'   needed for shuffling (e.g., for sequential algorithms), then first run
#'   \code{shuffle_infomap} separtely and provide the result as a list to
#'   \code{shuff_method}. This is because the ... argument passes additional
#'   arguments to Infomap, and not to \code{shuffle_infomap}. Significance is
#'   estimate as a 1-tailed test:
#'
#'   P_value = sum(L_sim<L)/nsim
#'
#'   This is the same common method to calculate significance for modularity,
#'   only that the goal is to minimize the map equation.
#'
#'   The \code{infomap_executable} argument from versions before 3.0.0 is no
#'   longer accepted. Use named options from the new infomap R package instead.
#'
#' @return An object of class \code{infomap_monolayer}, containing:
#'   \itemize{
#'   \item \code{call}: Reconstructed standalone command for the observed network;
#'   it was not executed by this function.
#'   \item \code{L}: Map equation codelength of the observed network.
#'   \item \code{m}: Number of top-level modules in the observed network.
#'   \item \code{modules}: Node IDs, names, flow, hierarchical module paths and
#'   available node metadata.
#'   \item \code{edge_list}: The input network's edge list.
#'   \item \code{L_sim}, \code{m_sim}: Codelengths and top-level module counts
#'   for shuffled networks, or NULL when \code{signif=FALSE}.
#'   \item \code{pvalue}: Fraction of shuffled codelengths smaller than the
#'   observed codelength, or NULL when \code{signif=FALSE}.
#'   \item \code{infomap_ver}: Description and version of the \code{infomap} R package.
#'   \item \code{call_args}: Infomap options for the web tool; included only
#'   when \code{return_web_input=TRUE}.
#'   \item \code{infomap_input}: Input file lines for the observed network;
#'   included only when \code{return_web_input=TRUE}.
#'   }
#'   To use the command or web tool, request web input and write it with
#'   \code{writeLines(result$infomap_input, 'infomap.txt')}. Options referencing
#'   other files require those files separately. Matching Infomap versions and
#'   settings are needed for comparable results.
#'
#' @seealso \code{create_monolayer_network, monolayer, shuffle_infomap, infomap_monolayer}
#'
#' @export
## @import dplyr
## @import magrittr
## @importFrom readr write_delim read_lines read_delim parse_number
## @importFrom stringr str_count
## @importFrom tidyr separate
#'   
run_infomap_monolayer <- function(x, 
                                  flow_model=NULL, 
                                  silent=FALSE, 
                                  trials=100, 
                                  two_level=TRUE, 
                                  seed=123, 
                                  signif=FALSE, 
                                  shuff_method=NULL, 
                                  nsim=1000, 
                                  verbose=TRUE, 
                                  return_web_input=FALSE,
                                  ...){
  dots <- list(...)
  .reject_standalone_arguments(dots)
  if (!inherits(x, 'monolayer')) stop('x must be of class monolayer')
  if (verbose) message('Running Infomap with the infomap R package...')

  observed <- create_infomap_linklist(x)
  options <- .merge_infomap_options(
    list(silent=silent, num_trials=trials, two_level=two_level,
         seed=seed, flow_model=flow_model), dots
  )
  node_names <- stats::setNames(as.character(observed$nodes$node_name),
                                as.character(observed$nodes$node_id))
  fit <- .run_infomap_links(observed$edge_list_infomap, options, node_names)

  paths <- fit$get_multilevel_modules(states=FALSE)
  depth <- max(lengths(paths))
  path_matrix <- do.call(rbind, lapply(paths, function(path) {
    c(as.numeric(path), rep(NA_real_, depth - length(path)))
  }))
  path_data <- as.data.frame(path_matrix)
  names(path_data) <- paste0('module_level', seq_len(depth))
  path_data$node_id <- as.numeric(names(paths))
  path_data$levels <- lengths(paths)

  module_data <- as.data.frame(fit, states=FALSE)
  modules <- module_data %>%
    select(node_id, flow) %>%
    full_join(path_data, by='node_id') %>%
    full_join(observed$nodes, by='node_id') %>%
    select(node_id, node_name, flow, levels, starts_with('module_level'), everything()) %>%
    arrange(node_id)

  call_args <- .infomap_arguments(options)
  out <- list(call=.infomap_command(call_args, 'infomap.txt'),
              L=fit$codelength,
              m=fit$num_top_modules, modules=modules,
              edge_list=x$edge_list, L_sim=NULL, m_sim=NULL, pvalue=NULL,
              infomap_ver=.infomap_version())
  if (return_web_input) {
    out$call_args <- call_args
    out$infomap_input <- .infomap_input_lines(observed$edge_list_infomap)
  }

  if (signif) {
    if (is.list(shuff_method) && !is.data.frame(shuff_method)) { # If list with shuffled networks is provided.
      shuffled_linklists <- shuff_method
      nsim <- length(shuffled_linklists)
    } else { # Otherwise, shuffle according to arguments.
      shuffled_linklists <- shuffle_infomap(x, shuff_method=shuff_method, nsim=nsim)
    }

    L_sim <- numeric(nsim)
    m_sim <- integer(nsim)
    for (simulation_index in seq_len(nsim)) {
      if (verbose) message('Running Infomap on shuffled network ', simulation_index, '/', nsim)
      shuffled_fit <- .run_infomap_links(shuffled_linklists[[simulation_index]], options)
      L_sim[simulation_index] <- shuffled_fit$codelength
      m_sim[simulation_index] <- shuffled_fit$num_top_modules
    }

    out$L_sim <- L_sim
    out$m_sim <- m_sim
    out$pvalue <- sum(L_sim < fit$codelength) / nsim
    if (out$pvalue == 0) warning('pvalue is not really 0; it is < ', 1 / nsim)
  }

  class(out) <- 'infomap_monolayer'
  return(out)
}
