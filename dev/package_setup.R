# Package creation scaffolding


#install.packages(c("usethis","devtools"))

usethis::create_package("C:/Dropbox/gbpartyscales")
usethis::use_git()
usethis::use_mit_license("Chris Prosser")
usethis::use_readme_rmd()
usethis::use_roxygen_md()
usethis::use_testthat(3)

# Runtime deps
usethis::use_package("ggplot2")   # works on 3.x and 4.x
usethis::use_package("rlang")
usethis::use_package("scales")
usethis::use_package("tools")     # for toTitleCase in label matching

# GitHub + CI
usethis::use_github()                         # accept prompts

usethis::use_git_ignore(c("dev/", ".Rprofile", ".Renviron", "gbpartyscales.Rproj"))
usethis::use_build_ignore(c("dev", "README.Rmd"))

# Versioning
# first time
usethis::use_news_md()

utils::packageVersion("gbpartyscales")

# everyday after a release
usethis::use_version("dev")

# releasing
devtools::document()
devtools::test()
devtools::check()
usethis::use_badge("R-CMD-check", "https://github.com/drcaprosser/gbpartyscales/actions", "https://github.com/drcaprosser/gbpartyscales/actions")

utils::packageVersion("gbpartyscales")
usethis::use_version("minor")
utils::packageVersion("gbpartyscales")

usethis::use_github()
