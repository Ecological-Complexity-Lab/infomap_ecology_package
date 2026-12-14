#' Run Infomap for multilayer networks
#'
#' Run Infomap for multilayer networks using a \code{multilayer} class object.
#' Returns the value of the map equation and a tibble with module affiliations
#' that includes additional node metadata (if exists).
#'
#' @param M An object of class \code{multilayer} (see package \code{emln} for definition).
#' @param flow_model See details in
#'   \href{https://www.mapequation.org/infomap/#ParamsAlgorithm}{https://www.mapequation.org/infomap/#ParamsAlgorithm}.
#' @param silent Suppress output from Infomap.
#' @param trials Number of independent Infomap trials.
#' @param seed Seed value for random number generation.
#' @param relax Should dynamics of movement between layers be fully encoded by
#'   interlayer edges, or should they be relaxed. See details.
#' @param multilayer_relax_rate Probability to relax the constraint to move only
#'   in the current layer.
#' @param multilayer_relax_limit Number of neighboring layers in each direction
#'   to relax to. If negative, relax to any layer.
#' @param multilayer_relax_limit_up Number of neighboring layers with higher id
#'   to relax to. If negative, relax to any layer. Useful for temporal networks.
#' @param multilayer_relax_limit_down Number of neighboring layers with lower id
#'   to relax to. If negative, relax to any layer. Useful for temporal networks.
#' @param temporal_network Is this a temporal network? See details.
#' @param return_web_input If TRUE, include the Infomap web tool arguments and
#'   network input in the result. Defaults to FALSE.
#' @param ... additional Infomap arguments as detailed in
#'   \code{infomap::Infomap()} documentation or \code{infomap::infomap_options()}.
#'
#' @details Currently only works with two-level solutions (no modules within
#'   modules).
#'
#'   When relax=F, Infomap uses an input format that gives full control of the
#'   dynamics, explicitly using interlayer edges, and no other movements are
#'   encoded. This uses the extended edge list format and you have to specify
#'   all intra-layer and inter-layer links explicitly.
#'
#'   However, it is often useful to consider a dynamics in which a random walker
#'   moves within a layer and with a given relax rate jumps to another layer
#'   without recording this movement, such that the constraints from moving in
#'   different layers can be gradually relaxed. This is obtained with a
#'   different input format that explicitly divides the links into intra-layer
#'   and inter-layer links. To use relaxation, you only specify intralayer edges
#'   (use `intra_output_extended=F` in `create_multilayer_object`) and the links
#'   between layers are generated automatically by inter-layer relaxation
#'   (parameter `multilayer-relax-rate`). Relaxing between layers can also be
#'   constrained by interlayer links. For this, include interlayer links and set
#'   `inter_output_extended=F` in `create_multilayer_object`. Relaxing requires
#'   specification of relax rates and limits. When these are not specified,
#'   Infomap uses defaults as detailed
#'   \href{https://www.mapequation.org/infomap/#Parameters}{here}.
#'
#'   If the multilayer is a temporal network, modules can be renamed to be
#'   placed in temporal order of appearance. This is done with
#'   \code{temporal_network=T}.
#'   
#'   Infomap runs in-process through the official \code{infomap} R package. The
#'   standalone executable and online upload/download workflow from versions
#'   before 3.0.0 are no longer supported. To continue using that workflow,
#'   install package version 2.0.3 (GitHub tag \code{v2.0.3}).
#'
#' @return An object of class \code{infomap_multilayer}, containing:
#'   \itemize{
#'   \item \code{call}: Reconstructed standalone command; it was not executed
#'   by this function.
#'   \item \code{L}: Map equation codelength of the network.
#'   \item \code{m}: Maximum module ID among the returned positive-flow state
#'   nodes. This can differ from the number of distinct IDs if IDs have gaps.
#'   \item \code{modules}: Node and layer IDs, module assignments, flow and
#'   available node metadata for state nodes with positive flow. Module IDs can
#'   be renamed in temporal order when \code{temporal_network=TRUE}.
#'   \item \code{infomap_ver}: Description and version of the \code{infomap} R package.
#'   \item \code{call_args}: Infomap options for the web tool; included only
#'   when \code{return_web_input=TRUE}.
#'   \item \code{infomap_input}: Multilayer input file lines; included only
#'   when \code{return_web_input=TRUE}.
#'   }
#'   To use the command or web tool, request web input and write it with
#'   \code{writeLines(result$infomap_input, 'infomap_multilayer.txt')}. Options
#'   referencing other files require those files separately. Matching Infomap
#'   versions and settings are needed for comparable results.
#'
#' @seealso \code{create_multilayer_object, multilayer, infomap_multilayer}
#'
#' @export
#'
#' @examples
#'  # Examples are available on our website 
#'  # https://ecological-complexity-lab.github.io/infomap_ecology_package/multilayer_relax_emln.html
#' 
#'
## @import dplyr
## @import magrittr
## @importFrom readr write_delim read_lines read_delim parse_number
## @importFrom stringr str_count
## @importFrom tidyr separate
#'   
run_infomap_multilayer <- function(M,
                                   flow_model=NULL,
                                   silent=TRUE,
                                   trials=100,
                                   seed=NULL,
                                   relax=FALSE,
                                   multilayer_relax_rate=0.1,
                                   multilayer_relax_limit=NULL,
                                   multilayer_relax_limit_up=NULL,
                                   multilayer_relax_limit_down=NULL,
                                   temporal_network=FALSE,
                                   return_web_input=FALSE,
                                   ...){
  dots <- list(...)
  .reject_standalone_arguments(dots)
  if (!inherits(M, 'multilayer')) stop('M must be of class multilayer')

  edges <- M$extended_ids[, c('layer_from', 'node_from', 'layer_to', 'node_to', 'weight')]
  edges[] <- lapply(edges, as.numeric)
  options <- .merge_infomap_options(
                          list(silent=silent, num_trials=trials, two_level=TRUE,
                               seed=seed, flow_model=flow_model), 
                          dots)
  if (relax) {
    options <- .merge_infomap_options(
      options,
      list(multilayer_relax_rate=multilayer_relax_rate,
           multilayer_relax_limit=multilayer_relax_limit,
           multilayer_relax_limit_up=multilayer_relax_limit_up,
           multilayer_relax_limit_down=multilayer_relax_limit_down)
    )
  }

  fit <- .new_infomap_run(options)
  if (relax) {
    intra <- edges[edges$layer_from == edges$layer_to, , drop=FALSE]
    inter <- edges[edges$layer_from != edges$layer_to, , drop=FALSE]
    if (!nrow(intra)) stop('Relaxed multilayer runs require at least one intra-layer link.')
    fit$add_multilayer_intra_links(
      data.frame(layer=intra$layer_from, node_from=intra$node_from,
                 node_to=intra$node_to, weight=intra$weight))
    if (nrow(inter)) {
      if (any(inter$node_from != inter$node_to)) {
        stop('With relax=TRUE, inter-layer links must connect the same physical node across layers.')
      }
      fit$add_multilayer_inter_links(
        data.frame(source_layer=inter$layer_from, node=inter$node_from,
                   target_layer=inter$layer_to, weight=inter$weight))
    }
  } else {
    fit$add_multilayer_links(edges)
  }
  fit$run()

  modules <- as.data.frame(fit, states=TRUE) %>%
    filter(flow > 0) %>%
    transmute(node_id=as.numeric(node_id), layer_id=as.numeric(layer_id),
              module=as.integer(module_id), flow=flow) %>%
    left_join(M$nodes, by='node_id') %>%
    select(node_id, starts_with('module'), everything()) %>%
    arrange(node_id, layer_id)

  if (temporal_network) {
    module_renaming <- modules %>%
      group_by(module) %>%
      summarise(birth_layer=min(layer_id), .groups='drop') %>%
      arrange(birth_layer, module) %>%
      mutate(module_renamed=row_number()) %>%
      select(module, module_renamed)
    modules <- modules %>%
      left_join(module_renaming, by='module') %>%
      select(-module) %>%
      rename(module=module_renamed)
  }

  if (!nrow(modules)) stop('Infomap returned no multilayer nodes with positive flow.')
  message('Partitioned into ', max(modules$module), ' modules.')
  call_args <- .infomap_arguments(options)
  out <- list(call=.infomap_command(call_args, 'infomap_multilayer.txt'),
              L=fit$codelength,
              m=max(modules$module), modules=modules,
              infomap_ver=.infomap_version())
  if (return_web_input) {
    if (relax) {
      infomap_input <- .infomap_input_lines(
        intra[, c('layer_from', 'node_from', 'node_to', 'weight')], '*Intra'
      )
      if (nrow(inter)) {
        infomap_input <- c(infomap_input, .infomap_input_lines(
          inter[, c('layer_from', 'node_from', 'layer_to', 'weight')], '*Inter'
        ))
      }
    } else {
      infomap_input <- .infomap_input_lines(edges, '*Multilayer')
    }
    out$call_args <- call_args
    out$infomap_input <- infomap_input
  }
  class(out) <- 'infomap_multilayer'
  return(out)
}

