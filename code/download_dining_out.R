library(tidyverse)

read_csv("https://data.cityofnewyork.us/resource/fpeh-f7ci.csv?$limit=50000") |>
  write_csv("data/dining_out_nyc.csv")