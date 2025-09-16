test_that("party_factor standardises labels and orders per mode", {
  # basic vector
  x <- c("Con","Conservatives","labour","Lib Dems","Green","Other")
  f <- gbpartyscales::party_factor(x, order = "seats_long", label_style = "short")
  expect_s3_class(f, "factor")
  expect_true(all(c("Conservative","Labour","Lib Dem","Green","Other") %in% levels(f)))
  # 'Labour' should come before 'Conservative' in seats_long
  expect_lt(match("Labour", levels(f)), match("Conservative", levels(f)))

  # alphabetical order uses display labels (short by default)
  f2 <- gbpartyscales::party_factor(x, order = "alphabetical")
  expect_lt(match("Conservative", levels(f2)), match("Labour", levels(f2)))

  # include_absent adds full level set (with 'Other' last)
  f3 <- gbpartyscales::party_factor(c("Con","Lab"), include_absent = TRUE)
  expect_identical(tail(levels(f3), 1), "Other")

  # data-driven order (by totals): Lab 9+4=13 > Con 10
  df <- data.frame(party = c("Con","Lab","Green","LD","Lab"),
                   votes = c(10,    9,    1,      3,    4))
  f4 <- gbpartyscales::party_factor(df$party,
                                    order = "data",
                                    by = df$votes,
                                    fun = sum,      # <-- add this
                                    desc = TRUE)
  expect_lt(match("Labour", levels(f4)), match("Conservative", levels(f4)))

  # median (the default) would rank Con (10) before Lab (median 6.5)
  f5 <- gbpartyscales::party_factor(df$party, order = "data", by = df$votes, desc = TRUE)
  expect_lt(match("Conservative", levels(f5)), match("Labour", levels(f5)))

})

test_that("party_factor leaves unknown labels as-is in levels", {
  x <- c("Con", "Mystery Party")
  expect_warning(
    f <- gbpartyscales::party_factor(x, order = "alphabetical"),
    "unknown party labels"
  )
  expect_true("Mystery Party" %in% levels(f))
})
