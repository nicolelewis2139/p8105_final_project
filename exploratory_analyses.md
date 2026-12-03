Exploratory Analyses
================
2026-12-03

``` r
library(tidyverse)
```

    ## ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ## ✔ dplyr     1.2.1     ✔ readr     2.2.0
    ## ✔ forcats   1.0.1     ✔ stringr   1.6.0
    ## ✔ ggplot2   4.0.3     ✔ tibble    3.3.1
    ## ✔ lubridate 1.9.5     ✔ tidyr     1.3.2
    ## ✔ purrr     1.2.2     
    ## ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ## ✖ dplyr::filter() masks stats::filter()
    ## ✖ dplyr::lag()    masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
library(geosphere)
library(leaflet)
```

## Michelin data

Import and clean

``` r
michelin_df = 
  read_csv("data/michelin_my_maps.csv") |> 
  janitor::clean_names() |> 
  filter(str_detect(location, "NY, USA")) |> 
  mutate(location = str_remove(location, ", NY, USA"),
         location = replace_values(location, "New York" ~ "Manhattan"),
         phone_number = as.character(phone_number))|> 
  filter(
    location %in% c(
      "Manhattan", "Brooklyn", "Queens", "Bronx", "Staten Island",
      "Astoria", "Long Island City", "Woodside", "Ridgewood")) |> 
  mutate(
    borough = replace_values(
      location, 
      c("Astoria", "Long Island City", "Woodside", "Ridgewood") ~ "Queens")) |> 
  select(name, address, location, borough, longitude, latitude, everything())
```

    ## Rows: 19985 Columns: 14
    ## ── Column specification ────────────────────────────────────────────────────────
    ## Delimiter: ","
    ## chr (10): Name, Address, Location, Price, Cuisine, Url, WebsiteUrl, Award, F...
    ## dbl  (4): Longitude, Latitude, PhoneNumber, GreenStar
    ## 
    ## ℹ Use `spec()` to retrieve the full column specification for this data.
    ## ℹ Specify the column types or set `show_col_types = FALSE` to quiet this message.

Counts

``` r
#Sample Counts
michelin_df |> 
  count(borough) |> 
  knitr::kable()
```

| borough       |   n |
|:--------------|----:|
| Bronx         |   5 |
| Brooklyn      |  74 |
| Manhattan     | 252 |
| Queens        |  21 |
| Staten Island |   3 |

``` r
michelin_df |> 
  count(borough, location) |> 
  knitr::kable()
```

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

``` r
#General
michelin_df |> 
  count(green_star)
```

    ## # A tibble: 2 × 2
    ##   green_star     n
    ##        <dbl> <int>
    ## 1          0   352
    ## 2          1     3

``` r
michelin_df |> 
  count(award)
```

    ## # A tibble: 5 × 2
    ##   award                    n
    ##   <chr>                <int>
    ## 1 1 Star                  50
    ## 2 2 Stars                 14
    ## 3 3 Stars                  5
    ## 4 Bib Gourmand            76
    ## 5 Selected Restaurants   210

## NYC Subway Data

``` r
nyc_subway = 
  read_csv("data/nyc_transit.csv") |> 
  janitor::clean_names() |> 
  filter(entry == "YES") |> 
  mutate(across(route1:route11, as.character)) |> 
  pivot_longer(
    route1:route11,
    names_to = "route_num",
    names_prefix = "route",
    values_to = "train",
    values_drop_na = TRUE) |> 
  mutate(
    train = str_to_upper(str_trim(train)),
    train = replace_values(train, "GS" ~ "S")) |> 
  select(station_name, train, entrance_latitude, entrance_longitude) |> 
  distinct()
```

    ## Rows: 1868 Columns: 32
    ## ── Column specification ────────────────────────────────────────────────────────
    ## Delimiter: ","
    ## chr (22): Division, Line, Station Name, Route1, Route2, Route3, Route4, Rout...
    ## dbl  (8): Station Latitude, Station Longitude, Route8, Route9, Route10, Rout...
    ## lgl  (2): ADA, Free Crossover
    ## 
    ## ℹ Use `spec()` to retrieve the full column specification for this data.
    ## ℹ Specify the column types or set `show_col_types = FALSE` to quiet this message.

## Michelin and Subway Data

``` r
#Distance from each restaurant to the nearest entrance for each train
michelin_train_df = 
  michelin_df |> 
  select(name, address, borough, award, price, latitude, longitude) |> 
  cross_join(nyc_subway) |> 
  mutate(
    dist_m = geosphere::distHaversine(
      cbind(longitude, latitude), 
      cbind(entrance_longitude, entrance_latitude)),
    walk_min = round(dist_m * 1.3 / 80)) |> 
  group_by(name, address, train) |> 
  slice_min(dist_m, n = 1, with_ties = FALSE) |> 
  ungroup() 

# trains within 15 min 
close_train_df = 
  michelin_train_df |> 
  filter(walk_min <= 15) |> view()

# nearest subway for every restaurant
michelin_nearest_df = 
  michelin_train_df |> 
  group_by(name, address) |> 
  slice_min(dist_m, n = 1, with_ties = FALSE) |> 
  ungroup()
```

``` r
library(plotly)
```

    ## 
    ## Attaching package: 'plotly'

    ## The following object is masked from 'package:ggplot2':
    ## 
    ##     last_plot

    ## The following object is masked from 'package:stats':
    ## 
    ##     filter

    ## The following object is masked from 'package:graphics':
    ## 
    ##     layout

``` r
# list of trains within 10 min for each restaurant
nearby_df = 
  michelin_train_df |> 
  filter(walk_min <= 10) |> 
  arrange(walk_min) |> 
  group_by(name, address) |> 
  summarize(
    nearby = str_c(train, " train at ", station_name, " (", walk_min, " min)", collapse = "<br>"),
    .groups = "drop")

map_df = 
  michelin_df |> 
  select(name, address, borough, award, price, latitude, longitude) |> 
  left_join(nearby_df, by = c("name", "address")) |> 
  mutate(nearby = replace_na(nearby, "No subway within a 10-minute walk"))
```

Ideas for Interactive Plots

``` r
#Interactive plot (with map)
#map_df |> 
#  plot_ly(
#    type = "scattermapbox", mode = "markers",
#    lat = ~latitude, lon = ~longitude,
#    color = ~award,
#    marker = list(size = 8, opacity = 0.8),
#    text = ~str_c(
#      "<b>", name, "</b><br>", award, " · ", price,
#      "<br><br><b>Trains within 10 min:</b><br>", nearby),
#    hoverinfo = "text") |> 
#  layout(
#    mapbox = list(
#      style = "open-street-map",
#      zoom = 10,
#      center = list(lat = 40.73, lon = -73.95)))

#Interactive scatter plot (no map)
#map_df |> 
#  plot_ly(
#    x = ~longitude, y = ~latitude,
#    type = "scatter", mode = "markers",
#    color = ~award, alpha = 0.7,
#    text = ~str_c(
#      "<b>", name, "</b><br>", award, " · ", price,
#      "<br><br><b>Trains within 10 min:</b><br>", nearby),
#    hoverinfo = "text") |> 
#  layout(
#    xaxis = list(title = "Longitude"),
#    yaxis = list(title = "Latitude", scaleanchor = "x"))
```
