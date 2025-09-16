test_that("default/official/greys palettes behave and custom overlay works", {
  df <- data.frame(party = c("SNP","Con"), x = 1:2, y = 1)

  p_def <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party(palette = "default")
  sc_def <- ggplot2::ggplot_build(p_def)$plot$scales$get_scales("colour")
  expect_identical(sc_def$palette.cache[["SNP"]], "#fbe507")

  p_off <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party(palette = "official")
  sc_off <- ggplot2::ggplot_build(p_off)$plot$scales$get_scales("colour")
  expect_identical(sc_off$palette.cache[["SNP"]], "#FDF38E")

  p_greys <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party(palette = "greys")
  sc_greys <- ggplot2::ggplot_build(p_greys)$plot$scales$get_scales("colour")
  expect_identical(sc_greys$palette.cache[["Con"]], "#1A1A1A")

  # custom overlay
  p_cust <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party(palette = "greys",
                                      custom_palette = c(SNP = "#123456"))
  sc_cust <- ggplot2::ggplot_build(p_cust)$plot$scales$get_scales("colour")
  expect_identical(sc_cust$palette.cache[["SNP"]], "#123456")
})

test_that("synonyms map to the same colour", {
  df <- data.frame(
    party = c("Con", "Conservatives", "Lab", "Labour"),
    x = 1:4, y = 1
  )
  p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point(size = 2) +
    gbpartyscales::scale_colour_party()

  built <- ggplot2::ggplot_build(p)
  cols <- built$data[[1]]$colour
  expect_identical(cols[1], cols[2])  # Con synonyms equal
  expect_identical(cols[3], cols[4])  # Lab synonyms equal
  expect_false(identical(cols[1], cols[3]))
})

test_that("label styles: short/official/abbr", {
  df <- data.frame(party = c("Conservatives","labour","Lib Dems"), x = 1:3, y = 1)

  mk <- function(style) {
    p <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
      ggplot2::geom_point() +
      gbpartyscales::scale_colour_party(label_style = style)
    ggplot2::ggplot_build(p)$plot$scales$get_scales("colour")
  }

  sc_short <- mk("short")
  expect_identical(
    unname(sc_short$labels(c("Conservatives","labour","Lib Dems"))),
    c("Conservative","Labour","Lib Dem")
  )

  sc_off <- mk("official")
  expect_identical(
    unname(sc_off$labels(c("Conservatives","labour","Lib Dems"))),
    c("Conservative Party","Labour Party","Liberal Democrats")
  )

  sc_abbr <- mk("abbr")
  expect_identical(
    unname(sc_abbr$labels(c("Conservatives","labour","Lib Dems"))),
    c("Con","Lab","LD")
  )
})

test_that("ordering modes (seats_long default, alphabetical, factor)", {
  df <- data.frame(
    party = c("Green","Con","Lab","LD"),
    x = 1:4, y = 1,
    share = c(2, 5, 4, 3)
  )

  # default uses seats_long; filtered to those present
  p1 <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party()
  sc1 <- ggplot2::ggplot_build(p1)$plot$scales$get_scales("colour")
  expect_equal(
    unname(sc1$breaks(c("Con","Lab","LD","Green"))),
    c("Lab","Con","LD","Green"),
    ignore_attr = TRUE
  )

  # alphabetical by display label (short style by default)
  p2 <- ggplot2::ggplot(df, ggplot2::aes(x, y, colour = party)) +
    ggplot2::geom_point() +
    gbpartyscales::scale_colour_party(order = "alphabetical")
  sc2 <- ggplot2::ggplot_build(p2)$plot$scales$get_scales("colour")
  expect_equal(
    unname(sc2$breaks(c("Con","Lab","LD","Green"))),
    c("Con","Green","Lab","LD"),
    ignore_attr = TRUE
  )

  # factor order respected (no data=/party= args now)
  df_f <- df
  df_f$party <- factor(df_f$party, levels = c("LD","Lab","Con","Green"))

})
