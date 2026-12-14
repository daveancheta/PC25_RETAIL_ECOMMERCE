
library(readxl)
library(dplyr)

d4_file <- list.files(
  "01_DATA/D4_VALIDATION",
  pattern = "\\.xlsx$",
  full.names = TRUE
)

excel_sheets(d4_file[1])

retail_2009_2010 <- read_excel(
  d4_file[1],
  sheet = "Year 2009-2010"
)

retail_2010_2011 <- read_excel(
  d4_file[1],
  sheet = "Year 2010-2011"
)

glimpse(retail_2009_2010)
glimpse(retail_2010_2011)
