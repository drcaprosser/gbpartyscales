#' Great Britain political party scales for ggplot2
#'
#' Discrete scales that map dataset-specific party labels
#' to canonical GB parties with standardised legend labels and ordering.
#' Palettes include a higher-contrast default colour for the SNP,
#' official colours, and fixed greys. You can override specific colours
#' via `custom_palette`.
#'
#' @details
#' *Ordering modes supported:*
#' - "seats_long": number of seats won 1945-2024 (default),
#' - "votes_long": number of votes won 1945-2024,
#' - "seats_2024": seats won in 2024,
#' - "votes_2024": votes won in 2024,
#' - "alphabetical"
#' - "factor": obey order of parties stored as a factor.
#'
#' If you want a custom order based on values, set your party variable's factor levels before plotting and use "factor".
#'
#' *Palettes:*
#' - "default": Official palette, but with higher-contrast SNP
#' - "official": Colours used by the parties themselves, via wikipedia
#' - "greys".
#'
#' Override colours with `custom_palette = c(SNP = "#fbe507", Con = "#005BBB")`.
#'
#' @inheritParams ggplot2::scale_colour_manual
#' @param con,lab,ld,snp,pc,green,reform,ukip,tig,bnp,other Extra synonyms per party.
#' @param case_insensitive Treat synonyms case-insensitively. Default `TRUE`.
#' @param label_style One of "short", "official", "abbr".
#' @param order One of "seats_long", "votes_long", "seats_2024", "votes_2024",
#'   "alphabetical", or "factor".
#' @param palette One of "default", "official", "greys". Default "default".
#' @param custom_palette Named vector overriding any subset of canonical keys.
#'
#' @aliases scale_color_party scale_colour_gbparty scale_color_gbparty
#' scale_fill_gbparty scale_shape_gbparty scale_linetype_gbparty
#'
#' @seealso [party_factor()], [gbparty_orders], [gbparty_palettes]
#'
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE)
#' df <- data.frame(
#'   party = factor(c("Con","Labour","Lib Dems","SNP","Other"),
#'                  levels = c("Labour","Con","Lib Dems","SNP","Other")),
#'   x = 1:5, y = c(5,4,3,2,1)
#' )
#' ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
#'   ggplot2::geom_point(size = 3) +
#'   scale_colour_party(order = "factor", palette = "default")
#'
#' @name scale_party
NULL

# ---- Base colours for GB parties (canonical keys) ---------------------------
.gbparty_palette <- c(
  Con    = "#0087DC",
  Lab    = "#E4003B",
  LD     = "#FAA61A",
  SNP    = "#FDF38E",
  PC     = "#005B54",
  Green  = "#02A95B",
  Reform = "#12B6CF",
  UKIP   = "#6D3177",
  TIG    = "#222221",
  BNP    = "#2e3b74",
  Other  = "#BDBDBD"
)

.gbparty_palette_grey <- c(
  Con    = "#1A1A1A",  # very dark
  Lab    = "#B3B3B3",  # light
  LD     = "#7F7F7F",  # mid
  Green  = "#999999",  # mid-light
  Reform = "#404040",  # dark-mid
  SNP    = "#D9D9D9",  # very light
  PC     = "#595959",  # mid-dark
  UKIP   = "#6B6B6B",  # near-mid
  TIG    = "#E6E6E6",  # ultra light (rare)
  BNP    = "#000000",  # black (rare)
  Other  = "#EEEEEE"   # lightest (background-safe)
)

.gbparty_shapes <- c(
  Con    = 16,  # filled circle
  Lab    = 15,  # filled square
  LD     = 0,   # open square
  Green  = 1,   # open circle
  Reform = 18,  # filled diamond
  UKIP   = 5,   # open diamond
  SNP    = 17,  # filled triangle up
  PC     = 2,   # open triangle up
  TIG    = 3,   # plus
  BNP    = 4,   # x
  Other  = 7    # triangle down (distinct, unobtrusive)
)

.gbparty_linetypes <- c(
  Con    = "44",     # longdash
  Lab    = "solid",
  LD     = "13",     # dotdash
  Green  = "33",     # medium dash
  Reform = "11",     # dotted
  SNP    = "42",     # long-short
  PC     = "3311",   # two mediums, two shorts
  UKIP   = "2242",   # varied
  TIG    = "3121",   # varied
  BNP    = "2211",   # short-long mix
  Other  = "1343"    # varied
)


# ---- Default synonyms per party --------------------------------------------
.gbparty_default_synonyms <- function() {
  list(
    Con    = c("Con","Conservative","Conservatives","Tory","Tories", "Conservative Party"),
    Lab    = c("Lab","Labour","Labour Party"),
    LD     = c("LD","Lib Dem","Lib Dems","Liberal Democrat","Liberal Democrats", "Lib", "Liberal", "Liberals"),
    SNP    = c("SNP","Scottish National Party", "Scottish National Party (SNP)"),
    PC     = c("PC","Plaid","Plaid Cymru"),
    Green  = c("Green","Greens","Green Party","Green Party of England and Wales", "Grn"),
    Reform = c("Reform","Reform UK","Brexit Party", "Ref", "RUK", "Brx"),
    UKIP   = c("UKIP","U.K.I.P.","UK Independence Party", "United Kingdom Independence Party"),
    TIG    = c("TIG","Change UK","The Independent Group","Change UK - The Independent Group"),
    BNP    = c("BNP","British National Party"),
    Other  = c("Other","Others","Ind","Independent", "Independents", "Independent Candidate", "Oth")
  )
}

.gbparty_case_variants <- function(x) unique(c(x, tolower(x), toupper(x), tools::toTitleCase(tolower(x))))

# ---- Label styles (canonical -> legend label) -------------------------------
.gbparty_label_styles <- function(style = c("short","official","abbr")) {
  style <- match.arg(style)
  switch(
    style,
    short = c(
      Con="Conservative", Lab="Labour", LD="Lib Dem", SNP="SNP", PC="Plaid Cymru",
      Green="Green", Reform="Reform UK", UKIP="UKIP", TIG="Change UK", BNP="BNP", Other="Other"
    ),
    official = c(
      Con="Conservative Party", Lab="Labour Party", LD="Liberal Democrats",
      SNP="Scottish National Party", PC="Plaid Cymru",
      Green="Green Party", Reform="Reform UK",
      UKIP="UK Independence Party", TIG="Change UK - The Independent Group",
      BNP="British National Party", Other="Other"
    ),
    abbr = c(
      Con="Con", Lab="Lab", LD="LD", SNP="SNP", PC="PC",
      Green="Green", Reform="Reform", UKIP="UKIP", TIG="TIG", BNP="BNP", Other="Other"
    )
  )
}

# Return a named palette vector for canonical keys
.gbparty_get_palette <- function(
    palette = c("default","official","greys"),
    custom_palette = NULL
) {
  palette <- match.arg(palette)

  pal <- switch(
    palette,
    default  = { p <- .gbparty_palette; p["SNP"] <- "#fbe507"; p },
    official =  .gbparty_palette,
    greys    =  .gbparty_palette_grey
  )

  # Overlay any user-provided custom colours (subset of canonical keys)
  if (!is.null(custom_palette)) {
    if (is.null(names(custom_palette)) || anyNA(names(custom_palette)) || any(names(custom_palette) == ""))
      stop("`custom_palette` must be a *named* vector with canonical keys.", call. = FALSE)

    bad <- setdiff(names(custom_palette), names(.gbparty_palette))
    if (length(bad))
      stop("Unknown canonical names in `custom_palette`: ",
           paste(sprintf("'%s'", bad), collapse = ", "), call. = FALSE)

    pal[names(custom_palette)] <- unname(custom_palette)
  }

  pal
}


# ---- Fixed party orders (canonical keys) ------------------------------------
#' @describeIn gbparty_orders Seats won 1945–2024 (default). Ties broken alphabetically; Other last.
#' @export
gbparty_order_seats_long <- c("Lab","Con","LD","SNP","PC","Green","Reform","UKIP","BNP","TIG","Other")

#' @describeIn gbparty_orders Votes won 1945–2024. Ties broken alphabetically; Other last.
#' @export
gbparty_order_votes_long <- c("Con","Lab","LD","SNP","UKIP","Green","Reform","PC","BNP","TIG","Other")

#' @describeIn gbparty_orders Seats won in the 2024 general election. Ties broken alphabetically; Other last.
#' @export
gbparty_order_seats_2024 <- c("Lab","Con","LD","SNP","Reform","Green","PC","BNP","TIG","UKIP","Other")

#' @describeIn gbparty_orders Votes won in the 2024 general election. Ties broken alphabetically; Other last.
#' @export
gbparty_order_votes_2024 <- c("Lab","Con","Reform","LD","Green","SNP","PC","UKIP","BNP","TIG","Other")

# default if you want a single name internally
.gbparty_order_default <- gbparty_order_seats_long

# ---- Build mapping: synonyms -> hex, and synonyms -> canonical key ----------
.gbparty_values_and_map <- function(
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE,
    palette = c("default","official","greys"),
    custom_palette = NULL
) {
  palette <- match.arg(palette)
  pal <- .gbparty_get_palette(palette, custom_palette)
  syn <- .gbparty_default_synonyms()
  add <- list(Con=con, Lab=lab, LD=ld, SNP=snp, PC=pc, Green=green,
              Reform=reform, UKIP=ukip, TIG=tig, BNP=bnp, Other=other)
  for (k in names(add)) if (!is.null(add[[k]])) syn[[k]] <- unique(c(syn[[k]], add[[k]]))

  if (case_insensitive) syn <- lapply(syn, .gbparty_case_variants) else syn <- lapply(syn, unique)
  for (k in names(syn)) syn[[k]] <- unique(c(k, syn[[k]]))  # include canonical key itself

  vals <- character(0)      # synonym -> hex
  syn2canon <- character(0) # synonym -> canonical
  for (k in names(pal)) {
    col <- pal[[k]]
    for (nm in syn[[k]]) {
      if (!nzchar(nm)) next
      if (nm %in% names(vals) && vals[[nm]] != col) {
        stop(sprintf("Synonym '%s' mapped to multiple parties (%s vs %s).", nm, vals[[nm]], col))
      }
      vals[[nm]] <- col
      syn2canon[[nm]] <- k
    }
  }
  list(values = vals, syn2canon = syn2canon)
}

# Map synonyms -> arbitrary canonical values (shapes/linetypes), and synonyms -> canonical keys
.gbparty_values_and_map_any <- function(
    values_named,  # named by canonical keys (Con, Lab, ...)
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE
) {
  syn <- .gbparty_default_synonyms()
  add <- list(Con=con, Lab=lab, LD=ld, SNP=snp, PC=pc, Green=green,
              Reform=reform, UKIP=ukip, TIG=tig, BNP=bnp, Other=other)
  for (k in names(add)) if (!is.null(add[[k]])) syn[[k]] <- unique(c(syn[[k]], add[[k]]))

  if (case_insensitive) syn <- lapply(syn, .gbparty_case_variants) else syn <- lapply(syn, unique)
  for (k in names(syn)) syn[[k]] <- unique(c(k, syn[[k]]))  # include canonical itself

  syn2canon <- character(0)
  for (k in names(values_named)) {
    for (nm in syn[[k]]) {
      if (!nzchar(nm)) next
      if (nm %in% names(syn2canon) && syn2canon[[nm]] != k) {
        stop(sprintf("Synonym '%s' mapped to multiple parties ('%s' vs '%s').", nm, syn2canon[[nm]], k), call. = FALSE)
      }
      syn2canon[[nm]] <- k
    }
  }

  values_out <- stats::setNames(
    vapply(names(syn2canon), function(nm) values_named[[ syn2canon[[nm]] ]], values_named[[1]]),
    names(syn2canon)
  )

  list(values = values_out, syn2canon = syn2canon)
}


# extend labels: known get nice labels; unknowns show raw string
.gbparty_labels_fun <- function(syn2canon, style = "short") {
  lbls <- .gbparty_label_styles(style)
  function(breaks) {
    breaks <- as.character(breaks)
    canon  <- unname(syn2canon[breaks])
    out    <- lbls[canon]
    out[is.na(out)] <- breaks[is.na(out)]   # <- show raw label for unknowns
    unname(out)
  }
}

# Order legend by canonical order (unknowns are not shown)
.gbparty_breaks_from_canon <- function(syn2canon, canon_order) {
  function(breaks) {
    breaks <- as.character(breaks)
    canon  <- unname(syn2canon[breaks])

    # If no canonical order provided, keep first occurrence of each canonical key
    # in the incoming order (often factor levels), and move "Other" to the end.
    if (is.null(canon_order) || length(canon_order) == 0L) {
      keep <- !duplicated(canon) & !is.na(canon)
      out  <- breaks[keep]
      out_canon <- unname(syn2canon[out])
      if ("Other" %in% out_canon) {
        i <- which(out_canon == "Other")[1]
        out <- c(out[-i], out[i])
      }
      return(out)
    }

    known_out <- vapply(canon_order, function(ca) {
      i <- which(canon == ca)[1]
      if (is.na(i)) NA_character_ else breaks[i]
    }, character(1))
    unname(stats::na.omit(known_out))
  }
}


# ---- Compute canonical order (no data-driven mode) --------------------------
#' @noRd
.gbparty_compute_canon_order <- function(
    mode = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor"),
    syn2canon, label_style = "short"
) {
  mode <- match.arg(mode)
  if (mode == "seats_long")  return(gbparty_order_seats_long)
  if (mode == "votes_long")  return(gbparty_order_votes_long)
  if (mode == "seats_2024")  return(gbparty_order_seats_2024)
  if (mode == "votes_2024")  return(gbparty_order_votes_2024)

  # collect canonical keys known to the mapper
  canon_present <- unique(unname(syn2canon))

  if (mode == "alphabetical") {
    lbls <- .gbparty_label_styles(label_style)
    ord  <- lbls[canon_present]
    canon <- canon_present[order(ord, na.last = TRUE)]
    if ("Other" %in% canon) canon <- c(setdiff(canon, "Other"), "Other")
    return(canon)
  }

  if (mode == "factor") {
    # signal "use incoming breaks order" (handled by breaks helper)
    return(character(0))
  }

  .gbparty_order_default
}


# ---- Exported scales ---------------------------------------------------------
#' Discrete colour scale for GB parties (synonyms, standard labels, simple order)
#' @rdname scale_party
#' @export
scale_colour_party <- function(
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE, label_style = c("short","official","abbr"),
    order = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor"),
    palette = c("default","official","greys"),
    custom_palette = NULL,
    na.value = "#FF00A8",
    ...
) {
  label_style <- match.arg(label_style)
  order  <- match.arg(order)
  palette <- match.arg(palette)

  vm <- .gbparty_values_and_map(
    con, lab, ld, snp, pc, green, reform, ukip, tig, bnp, other,
    case_insensitive = case_insensitive,
    palette = palette, custom_palette = custom_palette
  )

  canon_order <- .gbparty_compute_canon_order(order, vm$syn2canon, label_style)

  ggplot2::scale_colour_manual(
    values = vm$values,
    labels = .gbparty_labels_fun(vm$syn2canon, style = label_style),
    breaks = .gbparty_breaks_from_canon(vm$syn2canon, canon_order),
    na.value = na.value, ...
  )
}


#' Discrete fill scale for GB parties (synonyms, standard labels, simple order)
#' @rdname scale_party
#' @export
scale_fill_party <- function(
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE, label_style = c("short","official","abbr"),
    order = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor"),
    palette = c("default","official","greys"),
    custom_palette = NULL,
    na.value = "#FF00A8",
    ...
) {
  label_style <- match.arg(label_style)
  order  <- match.arg(order)
  palette <- match.arg(palette)

  vm <- .gbparty_values_and_map(
    con, lab, ld, snp, pc, green, reform, ukip, tig, bnp, other,
    case_insensitive = case_insensitive,
    palette = palette, custom_palette = custom_palette
  )

  canon_order <- .gbparty_compute_canon_order(order, vm$syn2canon, label_style)

  ggplot2::scale_fill_manual(
    values = vm$values,
    labels = .gbparty_labels_fun(vm$syn2canon, style = label_style),
    breaks = .gbparty_breaks_from_canon(vm$syn2canon, canon_order),
    na.value = na.value, ...
  )
}

#' Discrete shape scale for GB parties
#' @rdname scale_party
#' @param na.value Shape to use for unknown/missing labels (default 4, an 'x').
#' @export
scale_shape_party <- function(
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE, label_style = c("short","official","abbr"),
    order = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor"),
    na.value = 4,
    ...
) {
  label_style <- match.arg(label_style)
  order <- match.arg(order)

  vm <- .gbparty_values_and_map_any(
    .gbparty_shapes,
    con, lab, ld, snp, pc, green, reform, ukip, tig, bnp, other,
    case_insensitive = case_insensitive
  )

  canon_order <- .gbparty_compute_canon_order(order, vm$syn2canon, label_style)

  ggplot2::scale_shape_manual(
    values = vm$values,
    labels = .gbparty_labels_fun(vm$syn2canon, style = label_style),
    breaks = .gbparty_breaks_from_canon(vm$syn2canon, canon_order),
    na.value = na.value, ...
  )
}

#' Discrete LINETYPE scale for GB parties
#' @rdname scale_party
#' @param na.value Linetype to use for unknown/missing labels (default "longdash").
#' @export
scale_linetype_party <- function(
    con = NULL, lab = NULL, ld = NULL, snp = NULL, pc = NULL,
    green = NULL, reform = NULL, ukip = NULL, tig = NULL, bnp = NULL, other = NULL,
    case_insensitive = TRUE, label_style = c("short","official","abbr"),
    order = c("seats_long","votes_long","seats_2024","votes_2024","alphabetical","factor"),
    na.value = "longdash",
    ...
) {
  label_style <- match.arg(label_style)
  order <- match.arg(order)

  vm <- .gbparty_values_and_map_any(
    .gbparty_linetypes,
    con, lab, ld, snp, pc, green, reform, ukip, tig, bnp, other,
    case_insensitive = case_insensitive
  )

  canon_order <- .gbparty_compute_canon_order(order, vm$syn2canon, label_style)

  ggplot2::scale_linetype_manual(
    values = vm$values,
    labels = .gbparty_labels_fun(vm$syn2canon, style = label_style),
    breaks = .gbparty_breaks_from_canon(vm$syn2canon, canon_order),
    na.value = na.value, ...
  )
}



# Aliases (exported, but documented as aliases on the main page) --------------
#' @export
#' @noRd
scale_color_party <- scale_colour_party

#' @export
#' @noRd
scale_colour_gbparty <- scale_colour_party

#' @export
#' @noRd
scale_color_gbparty <- scale_colour_party

#' @export
#' @noRd
scale_fill_gbparty <- scale_fill_party

#' @export
#' @noRd
scale_shape_gbparty <- scale_shape_party

#' @export
#' @noRd
scale_linetype_gbparty <- scale_linetype_party
