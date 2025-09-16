
<!-- README.md is generated from README.Rmd. Please edit that file -->

# gbpartyscales

A lot of my work is about British elections, and I spend a lot of time
making plots in `R` using `ggplot2` that feature the British political
parties. Because of different naming conventions/whims of the person
compiling the data, the parties are often called different things in
different datasets (e.g. Con, Conservative, Conservatives, Conservative
Party), which means a lot of matching up names to colours etc. Rather
than continuing to remake and tweak the same colour palette over and
over, I thought I would make a little package that did most of the work
for you.

The goal of `gbpartyscales` is to match common synonyms for party names
to a *canonical* party name and use that to assign party colour, fill,
shape, and linetype, using ggplot-like function names:
`scale_colour_party()`, `scale_fill_party()`, `scale_shape_party()`, and
`scale_linetype_party()`. Within these functions there are options to
adjust the ordering of parties in the legend, choose the label, and pick
the colour palette.

There’s also a function to match and sort party names as a factor,
`party_factor()`, which uses the same matching and ordering rules as the
`scale_*_party()` functions.

## Installation

You can install `gbpartyscales` like so:

``` r
# install.packages("remotes")

remotes::install_github("drcaprosser/gbpartyscales")
```

## Example

The use case I had in mind in when I designed this package is a
situation in which you have a dataset with a variable containing party
names and you want to make a plot using party colours.

``` r
library(tidyverse)

# GB vote shares in 2019 and 2024
gb_shares <- tribble(
  ~Party, ~Election, ~`GB vote %`,
  "Con",      2019,        44.7,
  "Lab",      2019,        32.9,
  "LD",       2019,        11.9,
  "PC",       2019,         0.5,
  "SNP",      2019,         4.0,
  "Ref",      2019,         2.1,
  "Grn",      2019,         2.8,
  "Other",    2019,         1.1,
  "Con",      2024,        24.4,
  "Lab",      2024,        34.6,
  "LD",       2024,        12.6,
  "Ref",      2024,        14.7,
  "Grn",      2024,         6.9,
  "PC",       2024,         0.7,
  "SNP",      2024,         2.6,
  "Other",    2024,         3.5
)
```

Without adjusting the colours, a plot using this data might look like
this:

``` r
share_plot <- gb_shares %>%
  ggplot(aes(x = Election, y = `GB vote %`, colour = Party)) +
  geom_line() +
  geom_point(size = 3) +
  theme_bw() +
  scale_x_continuous(breaks = c(2019, 2024)) 

share_plot
```

<img src="man/figures/README-unnamed-chunk-3-1.png" width="100%" />

Using `gbpartyscales`, we can assign the parties the appropriate colours
and tidy up their names with the addition of one line of code:

``` r
library(gbpartyscales)

share_plot +
  scale_colour_party()
```

<img src="man/figures/README-unnamed-chunk-4-1.png" width="100%" />

So long as the names of the parties in the data match one of the aliases
in `gbpartyscales`, this should ‘just work’. You can also adjust the
colour palette; use fill, shape and linetype scales; add custom party
aliases; and use the same underlying matching and ordering to sort a
party factor variable.

## Parties

At the moment, `gbpartyscales` includes aliases and palettes for ten
parties, plus a collective ‘Other’ category: Conservatives, Labour,
Liberal Democrats, Scottish National Party, Plaid Cymru, Greens, Reform
UK, Change UK - The Independent Group, and the British National Party.
The choice of parties is driven by my own use, which in turn is driven
by the parties we’ve asked questions about on the [British Election
Study](https://www.britishelectionstudy.com/) Internet Panel (hence the
inclusion of the BNP and Change UK). I’m open to adding other parties
too (just ask), but I’ve got no idea if anyone is going to use this
other than me, so I thought I’d hold off on that for the moment.

The current version includes the following aliases for the parties
(please let me know if you’ve got suggestions for any others):

| Canonical | Aliases |
|:---|:---|
| Lab | Labour, Labour Party |
| Con | Conservative, Conservatives, Tory, Tories, Conservative Party |
| LD | Lib Dem, Lib Dems, Liberal Democrat, Liberal Democrats, Lib, Liberal, Liberals |
| SNP | Scottish National Party, Scottish National Party (SNP) |
| PC | Plaid, Plaid Cymru |
| Green | Greens, Green Party, Green Party of England and Wales, Grn |
| Reform | Reform UK, Brexit Party, Ref, RUK, Brx |
| UKIP | U.K.I.P., UK Independence Party, United Kingdom Independence Party |
| BNP | British National Party |
| TIG | Change UK, The Independent Group, Change UK - The Independent Group |
| Other | Others, Ind, Independent, Independents, Independent Candidate, Oth |

Canonical parties and current aliases

## Colour palettes

With one exception, the default colour palette uses party colours drawn
from this handy [Wikipedia list of party
colours](https://en.wikipedia.org/wiki/Wikipedia:WikiProject_Politics_of_the_United_Kingdom/Index_of_United_Kingdom_political_parties_meta_attributes),
which seems to be at least partly drawn from official party branding
guidelines. The exception is the colour for the Scottish National Party.
The SNP themselves use a very pale shade of yellow
(<span style="display:inline-block;width:0.9em;height:0.9em;background:#FDF38E;border:1px solid #999;vertical-align:-0.15em;margin:0 .25em 0 .15em;"></span><code>\#FDF38E</code>),
which is hard to see on a white background. Instead, I use a higher
contrast shade
(<span style="display:inline-block;width:0.9em;height:0.9em;background:#FBE507;border:1px solid #999;vertical-align:-0.15em;margin:0 .25em 0 .15em;"></span><code>\#FBE507</code>).

If you want to use the official SNP colour instead, you can set
`palette = "official"` (all the other colours are the same).

``` r
share_plot +
  scale_colour_party(palette = "official")
```

<img src="man/figures/README-unnamed-chunk-6-1.png" width="100%" />

There is also a greyscale palette called `"greys"`. It is next to
impossible to come up with a greyscale palette that will clearly
identify ten parties, so I have tried to prioritise contrast between the
most common use cases, which for me tend to be plots with Con, Lab, LD,
Ref and Green, followed by plots that add the SNP and Plaid Cymru. Even
with a smaller subset of the parties it is pretty difficult to track
which party is which, so I also recommend you use `linetype` and `shape`
to help distinguish between the parties.

``` r
share_plot +
  scale_colour_party(palette = "greys")
```

<img src="man/figures/README-unnamed-chunk-7-1.png" width="100%" />

You can also override any of the colours using the `custom_palette`
argument – this works by mapping the relevant canonical key to a
particular colour value. For example, if for some reason you wanted a
greyscale palette with the Labour party highlighted in fluorescent pink,
you could do this:

``` r
share_plot +
  scale_colour_party(palette = "greys", custom_palette = c(Lab = "#ff00ce"))
```

<img src="man/figures/README-unnamed-chunk-8-1.png" width="100%" />

## Fill

There is an analogous `scale_fill_party()` function that works in the
same way as `scale_colour_party()`.

``` r
gb_shares %>%
  filter(Election == 2024) %>% 
  ggplot(aes(x = Party, y = `GB vote %`, fill = Party)) +
  geom_col() +
  theme_bw() +
  scale_fill_party()
```

<img src="man/figures/README-unnamed-chunk-9-1.png" width="100%" />

## Line and shape scales

While using party colours makes it easy for politically aware people
with normal colour vision to identify parties, British party colours are
not colour-blind safe, and different types of colour vision deficiency
make it difficult to distinguish between some parties, as this
simulation (done using the `colorspace` package) makes clear.

<img src="man/figures/README-cvd-grid-1.png" width="100%" />

With this – and the `"greys"` palette – in mind, I’ve also included
`scale_shape_party()` and `scale_linetype_party()`, which work in the
same way as the other `scale_*_party()` functions.

``` r
gb_shares %>%
  ggplot(aes(x = Election, y = `GB vote %`, colour = Party, shape = Party, linetype = Party)) +
  geom_line() +
  geom_point(size = 3) +
  theme_bw() +
  scale_x_continuous(breaks = c(2019, 2024)) +
  scale_colour_party() +
  scale_shape_party() +
  scale_linetype_party()
```

<img src="man/figures/README-unnamed-chunk-10-1.png" width="100%" />

There’s not much rhyme or reason to the shape palette – I’ve made the
Scottish and Welsh nationalist parties (SNP/Plaid) triangles
(filled/hollow respectively) because they play similar roles in the
Scottish and Welsh party systems, and I’ve made UKIP and Reform diamonds
because of the overlap in history and personnel (filled/hollow
respectively). Otherwise the relationship between party and shape is
pretty arbitrary.

There’s even less logic behind the linetype palette – the lines are a
bit simpler for the larger parties, but otherwise the mapping is
arbitrary.

## Order of parties

By default, the parties are ordered in the legend according to the
number of seats they have won in general elections from 1945-2024
(`"seats_long"`). You can set the order of the parties explicitly using
the `order` argument. There are three other orderings based on electoral
performance: the number of votes they’ve won from 1945-2024
(`"votes_long"`), and the number of seats (`"seats_2024"`) and votes
(`"votes_2024"`) they won in 2024. In all cases, ties are broken
alphabetically.

``` r
# Votes 1945-2024 
share_plot +
  scale_colour_party(order = "votes_long") 
```

<img src="man/figures/README-unnamed-chunk-11-1.png" width="100%" />

``` r
# Seats 2024 
share_plot +
  scale_colour_party(order = "seats_2024") 
```

<img src="man/figures/README-unnamed-chunk-11-2.png" width="100%" />

``` r
# Votes 2024 
share_plot +
  scale_colour_party(order = "votes_2024") 
```

<img src="man/figures/README-unnamed-chunk-11-3.png" width="100%" />

You can also order the parties alphabetically (`"alphabetical"`).

``` r
# Alphabetical
share_plot +
  scale_colour_party(order = "alphabetical") 
```

<img src="man/figures/README-unnamed-chunk-12-1.png" width="100%" />

If the party variable is a factor, you can also order the legend
according to the order of the factor variable.

``` r
# Factor
gb_shares %>% 
  mutate(
    Party = factor(Party, levels = c("Grn", "PC", "SNP", "Lab", "LD", "Con", "Ref", "Other"))
  ) %>%
  ggplot(aes(x = Election, y = `GB vote %`, colour = Party)) +
  geom_line() +
  geom_point(size = 3) +
  theme_bw() +
  scale_x_continuous(breaks = c(2019, 2024)) +
  scale_colour_party(order = "factor")
```

<img src="man/figures/README-unnamed-chunk-13-1.png" width="100%" />

## party_factor()

There is also a function – `party_factor()` – which uses the same party
alias mapping to make a party-factor variable.

This is particularly useful if you want to control the plotting order
and labelling when using the parties as a discrete axis scale.

Without turning the party variable into a factor, a bar chart of votes
by party in each election might look like this, with a sorted legend but
the parties sorted alphabetically on the y-axis:

``` r
gb_shares %>%
  ggplot(aes(x = `GB vote %`, y = Party, fill = Party)) +
  geom_col() +
  theme_bw() +
  facet_wrap(~Election) +
  scale_y_discrete(lim = rev) +
  scale_fill_party()
```

<img src="man/figures/README-unnamed-chunk-14-1.png" width="100%" />

Using `party_factor()` we can make order the parties following the same
rules as the `scale_*_party()` functions. Here we sort by the default
`"seats_long"` ordering.

``` r
gb_shares %>%
  mutate(Party = party_factor(Party)) %>% 
  ggplot(aes(x = `GB vote %`, y = Party, fill = Party)) +
  geom_col() +
  theme_bw() +
  facet_wrap(~Election) +
  scale_y_discrete(lim = rev) +
  scale_fill_party()
```

<img src="man/figures/README-unnamed-chunk-15-1.png" width="100%" />

As well as the order options found in the `scale_*_party()` functions,
`party_factor()` also lets you sort by another variable in the data with
`order = "data"` and `by = <column>`. The default summary is `median`
and ordering is descending; change these with `fun` and `desc`. “Other”
is always placed last.

``` r
gb_shares %>%
  mutate(Party = party_factor(Party, order = "data", by = `GB vote %`)) %>% 
  ggplot(aes(x = `GB vote %`, y = Party, fill = Party)) +
  geom_col() +
  theme_bw() +
  facet_wrap(~Election) +
  scale_y_discrete(lim = rev) +
  scale_fill_party()
```

<img src="man/figures/README-unnamed-chunk-16-1.png" width="100%" />

## Party labels

In all the `scale_*_party()` functions and `party_factor()`, there is an
option to control how the parties are labelled via the `label_style`
argument. At the moment there are three options: `"short"` (the
default), `"official"`, and `"abbr"`.

``` r
# "official" party labels
share_plot +
  scale_colour_party(label_style = "official") 
```

<img src="man/figures/README-unnamed-chunk-17-1.png" width="100%" />

``` r
# "abbr" party labels
share_plot +
  scale_colour_party(label_style = "abbr") 
```

<img src="man/figures/README-unnamed-chunk-17-2.png" width="100%" />

## Custom aliases

Inevitably there will be party aliases I haven’t thought of yet, and so
`gbpartyscales` won’t pick them up.

Imagine our 2019-2024 shares data looked like this instead:

``` r
# GB vote shares in 2019 and 2024 with unusual aliases for Con and LD
gb_shares2 <- tribble(
  ~Party, ~Election, ~`GB vote %`,
  "Conserv",  2019,        44.7,
  "Lab",      2019,        32.9,
  "LDem",     2019,        11.9,
  "PC",       2019,         0.5,
  "SNP",      2019,         4.0,
  "Ref",      2019,         2.1,
  "Grn",      2019,         2.8,
  "Other",    2019,         1.1,
  "Conserv",  2024,        24.4,
  "Lab",      2024,        34.6,
  "LDem",     2024,        12.6,
  "Ref",      2024,        14.7,
  "Grn",      2024,         6.9,
  "PC",       2024,         0.7,
  "SNP",      2024,         2.6,
  "Other",    2024,         3.5
)
```

When this happens, `gbpartyscales` will still work for the other
parties, but the unknown parties will be coloured bright pink
(<span style="display:inline-block;width:0.9em;height:0.9em;background:#FF00A8;border:1px solid #999;vertical-align:-0.15em;margin:0 .25em 0 .15em;"></span><code>\#FF00A8</code>
– you can change this via the `na.value` argument if you want) and will
be missing from the legend.

``` r
 share_plot2 <- gb_shares2 %>%
  ggplot(aes(x = Election, y = `GB vote %`, colour = Party)) +
  geom_line() +
  geom_point(size = 3) +
  theme_bw() +
  scale_x_continuous(breaks = c(2019, 2024)) 

share_plot2 +
  scale_colour_party()
```

<img src="man/figures/README-unnamed-chunk-19-1.png" width="100%" />

Fortunately, it is easy to add custom party aliases via arguments for
each party using their lowercase canonical name.

``` r
share_plot2 +
  scale_colour_party(con = "Conserv", ld = "LDem")
```

<img src="man/figures/README-unnamed-chunk-20-1.png" width="100%" />

`party_factor()` works in the same way, but will give you a warning when
it encounters an alias it doesn’t know.

``` r
gb_shares2 %>%
  mutate(Party = party_factor(Party))
#> Warning: There was 1 warning in `mutate()`.
#> ℹ In argument: `Party = party_factor(Party)`.
#> Caused by warning:
#> ! gbpartyscales::party_factor: unknown party labels: 'Conserv', 'LDem'
#> # A tibble: 16 × 3
#>    Party       Election `GB vote %`
#>    <fct>          <dbl>       <dbl>
#>  1 Conserv         2019        44.7
#>  2 Labour          2019        32.9
#>  3 LDem            2019        11.9
#>  4 Plaid Cymru     2019         0.5
#>  5 SNP             2019         4  
#>  6 Reform UK       2019         2.1
#>  7 Green           2019         2.8
#>  8 Other           2019         1.1
#>  9 Conserv         2024        24.4
#> 10 Labour          2024        34.6
#> 11 LDem            2024        12.6
#> 12 Reform UK       2024        14.7
#> 13 Green           2024         6.9
#> 14 Plaid Cymru     2024         0.7
#> 15 SNP             2024         2.6
#> 16 Other           2024         3.5
```

(I tried to add the same warning to the `scale_*_party()` functions, but
couldn’t get it to work for reasons to do with the order ggplot handles
things that I don’t fully understand).

To add these aliases to `party_factor()`, we do the same thing as
before.

``` r
gb_shares2 %>%
  mutate(Party = party_factor(Party, con = "Conserv", ld = "LDem"))
#> # A tibble: 16 × 3
#>    Party        Election `GB vote %`
#>    <fct>           <dbl>       <dbl>
#>  1 Conservative     2019        44.7
#>  2 Labour           2019        32.9
#>  3 Lib Dem          2019        11.9
#>  4 Plaid Cymru      2019         0.5
#>  5 SNP              2019         4  
#>  6 Reform UK        2019         2.1
#>  7 Green            2019         2.8
#>  8 Other            2019         1.1
#>  9 Conservative     2024        24.4
#> 10 Labour           2024        34.6
#> 11 Lib Dem          2024        12.6
#> 12 Reform UK        2024        14.7
#> 13 Green            2024         6.9
#> 14 Plaid Cymru      2024         0.7
#> 15 SNP              2024         2.6
#> 16 Other            2024         3.5
```

It’s easy enough to add additional aliases, so just let me know if there
are any obvious ones I’ve missed.
