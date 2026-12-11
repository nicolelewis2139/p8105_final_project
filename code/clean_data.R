library(tidyverse)
library(geosphere)
library(leaflet)
library(plotly)
library(dplyr)

# ----- Import & Clean Data -----

michelin_additions = read_csv("data/michelin_additions.csv")

michelin_df = 
  read_csv("data/michelin_my_maps.csv") |> 
  janitor::clean_names() |> 
  filter(str_detect(location, "NY, USA")) |> 
  mutate(location = str_remove(location, ", NY, USA"),
         location = replace_values(location, "New York" ~ "Manhattan"),
         phone_number = as.character(phone_number)) |> 
  filter(
    location %in% c("Manhattan", "Brooklyn", "Queens", "Bronx", "Staten Island",
                    "Astoria", "Long Island City", "Woodside", "Ridgewood")) |> 
  bind_rows(michelin_additions) |>
  mutate(
    borough = replace_values(
      location,
      c("Astoria", "Long Island City", "Woodside", "Ridgewood") ~ "Queens"),
    award = factor(award, levels = c("Selected Restaurants", "Bib Gourmand",
                                     "1 Star", "2 Stars", "3 Stars")),
    price = factor(price, levels = c("$", "$$", "$$$", "$$$$"))) |>
  select(name, address, location, borough, longitude, latitude, everything())

# ---- Michelin dietary tags (collected by hand from the Michelin Guide site) ----

dietary_df =
  read_csv("data/michelin_dietary_options.csv") |>
  select(name, address, gluten_free_options:vegetarian_menu) |>
  mutate(across(gluten_free_options:vegetarian_menu, \(x) replace_na(x, 0)))

michelin_df =
  michelin_df |>
  left_join(dietary_df, by = c("name", "address"))

stopifnot(nrow(michelin_df) == 358,
          !anyNA(michelin_df$vegan_options),
          !anyNA(michelin_df$latitude))

# ----- NYC Subway Data -----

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

# ----- Michelin x Subway Data -----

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

# single nearest subway entrance per restaurant
michelin_nearest_df = 
  michelin_train_df |> 
  group_by(name, address) |> 
  slice_min(dist_m, n = 1, with_ties = FALSE) |> 
  ungroup()

# list of trains within 10 min for each restaurant
nearby_df = 
  michelin_train_df |> 
  filter(walk_min <= 10) |> 
  arrange(walk_min) |> 
  group_by(name, address) |> 
  summarize(
    nearby = str_c(train, " train at ", station_name,
                   " (", walk_min, " min)", collapse = "<br>"),
    .groups = "drop")

# trains within 15 min 
close_train_df = 
  michelin_train_df |> 
  filter(walk_min <= 15)

guide_df =
  michelin_df |>
  select(name, address, borough, cuisine, award, price,
         website_url, latitude, longitude,
         gluten_free_options:vegetarian_menu) |>
  left_join(nearby_df, by = c("name", "address")) |>
  left_join(
    michelin_nearest_df |>
      select(name, address,
             nearest_station = station_name,
             nearest_train = train,
             walk_min),
    by = c("name", "address")) |>
  mutate(
    nearby = replace_na(nearby, "No subway within a 10-minute walk"),
    
    # readable list of Michelin's dietary tags for the popup and table
    dietary_tags = str_c(
      if_else(vegetarian_options == 1, "Vegetarian options, ", ""),
      if_else(vegetarian_menu == 1, "Vegetarian menu, ", ""),
      if_else(vegan_options == 1, "Vegan options, ", ""),
      if_else(gluten_free_options == 1, "Gluten-free options, ", ""),
      if_else(halal_options == 1, "Halal options, ", ""),
      if_else(kosher_options == 1, "Kosher options, ", "")) |>
      str_remove(", $"),
    dietary_tags = if_else(dietary_tags == "", "None listed", dietary_tags),
    
    # Yes/No columns for the guide's filters
    vegetarian = if_else(vegetarian_options == 1 | vegetarian_menu == 1, "Yes", "No"),
    vegan = if_else(vegan_options == 1, "Yes", "No"),
    gluten_free = if_else(gluten_free_options == 1, "Yes", "No"),
    
    website_link = if_else(
      is.na(website_url),
      "",
      str_c("<br><a href='", website_url, "' target='_blank'>Restaurant website</a>")),
    popup = str_c(
      "<b>", name, "</b><br>",
      as.character(award), " · ",
      coalesce(as.character(price), "Price n/a"), " · ", cuisine,
      "<br><b>Dietary (per Michelin):</b> ", dietary_tags,
      "<br><br><b>Trains within 10 min:</b><br>", nearby,
      website_link))

stopifnot(nrow(guide_df) == nrow(michelin_df))

# ----- Save for each .Rmd file -----

write_rds(michelin_df, "data/clean/michelin_nyc.rds")
write_rds(michelin_nearest_df, "data/clean/michelin_nearest.rds")
write_rds(guide_df, "data/clean/guide.rds")
write_rds(nyc_subway, "data/clean/subway_entrances.rds")