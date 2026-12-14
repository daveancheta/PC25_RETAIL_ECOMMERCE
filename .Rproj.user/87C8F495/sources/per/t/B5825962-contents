
library(tidyverse)
library(janitor)

leads <- read_csv(
  "01_DATA/D2_SUPPLEMENTARY/olist_marketing_qualified_leads_dataset.csv"
)

closed_deals <- read_csv(
  "01_DATA/D2_SUPPLEMENTARY/olist_closed_deals_dataset.csv"
)

glimpse(leads)
glimpse(closed_deals)

# Check how many sellers are in the closed deals data
n_distinct(closed_deals$seller_id)
