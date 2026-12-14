
library(tidyverse)
library(janitor)

orders <- read_csv(
  "01_DATA/D1_PRIMARY/olist_orders_dataset.csv"
)

items <- read_csv(
  "01_DATA/D1_PRIMARY/olist_order_items_dataset.csv"
)

customers <- read_csv(
  "01_DATA/D1_PRIMARY/olist_customers_dataset.csv"
)

payments <- read_csv(
  "01_DATA/D1_PRIMARY/olist_order_payments_dataset.csv"
)

reviews <- read_csv(
  "01_DATA/D1_PRIMARY/olist_order_reviews_dataset.csv"
)

products <- read_csv(
  "01_DATA/D1_PRIMARY/olist_products_dataset.csv"
)

sellers <- read_csv(
  "01_DATA/D1_PRIMARY/olist_sellers_dataset.csv"
)

# Check the imported data
glimpse(orders)
glimpse(items)
glimpse(customers)
glimpse(payments)


colSums(is.na(orders))
colSums(is.na(items))
colSums(is.na(customers))
colSums(is.na(payments))
colSums(is.na(reviews))


sum(duplicated(orders))
sum(duplicated(items))
sum(duplicated(customers))


orders <- orders %>%
  mutate(
    order_purchase_timestamp =
      ymd_hms(order_purchase_timestamp)
  )

summary(orders$order_purchase_timestamp)


clean_orders <- orders %>%
  distinct(order_id, .keep_all = TRUE) %>%
  filter(!is.na(order_id))

write_csv(
  clean_orders,
  "02_CLEANED_DATA/clean_orders.csv"
)


