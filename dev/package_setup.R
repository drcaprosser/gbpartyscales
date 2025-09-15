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

# Nice-to-have (optional)
usethis::use_package("knitr", type = "Suggests")
usethis::use_package("rmarkdown", type = "Suggests")

# GitHub + CI
usethis::use_github()                         # accept prompts
usethis::use_github_action_check_standard()   # R CMD check on push/PR
