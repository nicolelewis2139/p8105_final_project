Exploratory Analyses
================
2026-12-03

## Michelin data

Import and clean

Counts

| borough       |   n |
|:--------------|----:|
| Bronx         |   5 |
| Brooklyn      |  74 |
| Manhattan     | 252 |
| Queens        |  21 |
| Staten Island |   3 |

| borough       | location         |   n |
|:--------------|:-----------------|----:|
| Bronx         | Bronx            |   5 |
| Brooklyn      | Brooklyn         |  74 |
| Manhattan     | Manhattan        | 252 |
| Queens        | Astoria          |   1 |
| Queens        | Long Island City |   1 |
| Queens        | Queens           |  17 |
| Queens        | Ridgewood        |   1 |
| Queens        | Woodside         |   1 |
| Staten Island | Staten Island    |   3 |

    ## # A tibble: 2 × 2
    ##   green_star     n
    ##        <dbl> <int>
    ## 1          0   352
    ## 2          1     3

    ## # A tibble: 5 × 2
    ##   award                    n
    ##   <chr>                <int>
    ## 1 1 Star                  50
    ## 2 2 Stars                 14
    ## 3 3 Stars                  5
    ## 4 Bib Gourmand            76
    ## 5 Selected Restaurants   210

## NYC Subway Data

## Michelin and Subway Data

Ideas for Interactive Plots
