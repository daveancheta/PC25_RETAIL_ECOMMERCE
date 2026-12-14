
library(readxl)

psa_file <- list.files(
  "01_DATA/D3_TIME_SERIES",
  pattern = "\\.xlsx$",
  full.names = TRUE
)

excel_sheets(psa_file[1])

# Inspect the worksheet names first.
# Then replace "Table 14" below with the
# exact worksheet name shown by excel_sheets().
psa_data <- read_excel(
  psa_file[1],
  sheet = "table 14"
)

View(psa_data)
