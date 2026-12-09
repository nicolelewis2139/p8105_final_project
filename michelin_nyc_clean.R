library(tidyverse)

michelin_df = read_csv("data/michelin_my_maps.csv") |>
  janitor::clean_names() |>
  filter(location %in% c("New York, NY, USA",
                         "Brooklyn, NY, USA",
                         "Queens, NY, USA",
                         "Bronx, NY, USA",
                         "Staten Island, NY, USA",
                         "Astoria, NY, USA",
                         "Long Island City, NY, USA",
                         "Woodside, NY, USA",
                         "Ridgewood, NY, USA")) |>
  mutate(borough = 
           case_match(
             location,
             "New York, NY, USA" ~ "Manhattan",
             c("Queens, NY, USA",
               "Astoria, NY, USA",
               "Long Island City, NY, USA",
               "Woodside, NY, USA",
               "Ridgewood, NY, USA") ~ "Queens",
             "Bronx, NY, USA" ~ "Bronx",
             "Staten Island, NY, USA" ~ "Staten Island",
             "Brooklyn, NY, USA" ~ "Brooklyn")) |>
  mutate(award = factor(award, levels = c("Selected Restaurants", "Bib Gourmand", "1 Star", "2 Stars", "3 Stars")),
         price = factor(price, levels = c("$", "$$", "$$$", "$$$$"))
  )

write_rds(michelin_df, "data/michelin_nyc_clean.rds")