#' Standardise and order a party variable (and turn into a factor)
#'
#' Convert dataset-specific party labels (synonyms) to canonical GB parties,
#' apply a label style, and return an factor using the same ordering
#' modes as [scale_colour_party()] / [scale_fill_party()].
#'
#' @param party A party column (bare) or vector.
#' @param order One of `"seats_long"`, `"votes_long"`, `"seats_2024"`, `"votes_2024"`,
#'   `"alphabetical"`, `"factor"`, `"data"`. Default `"seats_long"`.
#' @param by Bare column used when `order = "data"` (e.g., total votes/share).
#' @param label_style One of `"short"`, `"official"`, `"abbr"`.
#' @param include_absent If `TRUE`, include levels that don't appear in `party`.
#' @param warn_unknown If `TRUE`, warn about labels not recognised by the synonym map.
#' @param fun,desc Summary function and direction for `order = "data"`.
#' @param case_insensitive Treat synonyms case-insensitively.
#' @param con,lab,ld,snp,pc,green,reform,ukip,tig,bnp,other Extra synonyms per party.
#' @returns An ordered factor.
#' @examples
#' party_factor(c("Con","Conservatives","labour","Lib Dems","Green"))
#' @export
party_factor <- function(
    party, order = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor","data"),
    by = NULL,
    label_style = c("short","official","abbr"),
    include_absent = FALSE, warn_unknown = TRUE,
    fun = stats::median, desc = TRUE, case_insensitive = TRUE,
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL
) {
  order <- match.arg(order)
  label_style <- match.arg(label_style)

  party_quo <- rlang::enquo(party)
  by_quo    <- rlang::enquo(by)

  # Evaluate in data-masked contexts (dplyr) OR plain vectors
  party_vec <- rlang::eval_tidy(party_quo)
  by_vec    <- if (!rlang::quo_is_missing(by_quo)) rlang::eval_tidy(by_quo) else NULL

  # Build mapping (synonym -> canonical / colour); no data arg needed here
  vm <- .gbparty_values_and_map(con, lab, ld, snp, pc, green, reform, ukip, tig, bnp, other,
                                case_insensitive = case_insensitive)

  # Warn on unknown labels (based on raw input)
  if (isTRUE(warn_unknown)) {
    unk <- setdiff(unique(as.character(party_vec)), names(vm$values))
    if (length(unk)) {
      warning(sprintf("gbpartyscales::party_factor: unknown party labels: %s",
                      paste(sprintf("'%s'", unk), collapse = ", ")),
              call. = FALSE)
    }
  }

  # Map to display labels up-front
  label_fun <- .gbparty_labels_fun(vm$syn2canon, style = label_style)
  disp_vec  <- label_fun(as.character(party_vec))   # NA if unknown

  # Compute desired canonical order -> display order
  canon_all <- unique(unname(vm$syn2canon))         # all known canon keys
  canon_present <- unique(unname(vm$syn2canon[as.character(party_vec)]))
  canon_present <- canon_present[!is.na(canon_present)]

  canon_order <- switch(
    order,
    seats_long = gbparty_order_seats_long,
    votes_long = gbparty_order_votes_long,
    seats_2024 = gbparty_order_seats_2024,
    votes_2024 = gbparty_order_votes_2024,
    alphabetical= {
      lbls <- .gbparty_label_styles(label_style)
      canon <- canon_present[order(lbls[canon_present], na.last = TRUE)]
      if ("Other" %in% canon) canon <- c(setdiff(canon, "Other"), "Other")
      canon
    },
    factor = {
      if (is.factor(party_vec)) {
        canon <- unique(unname(vm$syn2canon[levels(party_vec)]))
      } else {
        canon <- unique(unname(vm$syn2canon[sort(unique(as.character(party_vec)))]))
      }
      canon <- canon[!is.na(canon)]
      if ("Other" %in% canon) canon <- c(setdiff(canon, "Other"), "Other")
      canon
    },
    data = {
      if (is.null(by_vec)) stop("For order = 'data', supply a `by` column (bare).", call. = FALSE)
      canon <- unname(vm$syn2canon[as.character(party_vec)])
      ok <- !is.na(canon) & !is.na(by_vec)
      if (!any(ok)) character(0) else {
        agg <- tapply(by_vec[ok], canon[ok], FUN = fun)
        ord <- sort(agg, decreasing = isTRUE(desc))
        canon <- names(ord)
        if ("Other" %in% canon) canon <- c(setdiff(canon, "Other"), "Other")
        canon
      }
    }
  )

  lbl_map <- .gbparty_label_styles(label_style)      # canonical -> display label
  ordered_display <- unname(lbl_map[canon_order])    # desired label order

  present <- unique(disp_vec[!is.na(disp_vec)])
  base_levels <- if (isTRUE(include_absent)) ordered_display else intersect(ordered_display, present)

  # Unknowns (not in our canonical set) go at the end, sorted
  unknowns <- setdiff(present, ordered_display)
  levels_final <- c(base_levels, sort(unknowns))

  factor(disp_vec, levels = levels_final)
}
