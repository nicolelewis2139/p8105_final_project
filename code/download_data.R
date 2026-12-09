# code/download_data.R
# Downloads raw data from live web sources so the site never downloads
# anything while rendering.
#
# Run this only when you want fresh data, then commit the CSV it writes.
# code/clean_data.R reads the local copy, not the web.
#
# Source: NYC Open Data, Dining Out NYC permit records (dataset fpeh-f7ci)
#   https://data.cityofnewyork.us/resource/fpeh-f7ci.csv
# Downloaded: 2026-12-09  (update this date whenever you re-run)
#
# Note: read_csv() on this URL fails with "cannot open the connection",
# so the file is saved with download.file() instead.

library(tidyverse)

download.file(
  "https://data.cityofnewyork.us/resource/fpeh-f7ci.csv?$limit=50000",
  "data/dining_out_permits.csv",
  mode = "wb"
)

# The API stops at $limit, so a row count equal to the limit means
# some permits were cut off.
dining_n = nrow(read_csv("data/dining_out_permits.csv", show_col_types = FALSE))

if (dining_n == 50000) {
  warning("Download hit the 50,000-row limit; some permits are missing.")
}