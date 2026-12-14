# Phase 6 dashboard

This project uses a Shiny app because it supports the date-range and category controls as well as separate views for the distinct datasets. The app is in `app.R` and uses the existing project folders; it does not copy or alter the raw data.

## Run it in RStudio

1. Open `PC25_RETAIL_ECOMMERCE.Rproj` in RStudio.
2. Open `06_DASHBOARD/app.R`.
3. Install any missing packages once:

   ```r
   install.packages(c("shiny", "tidyverse", "lubridate", "readxl", "janitor", "plotly"))
   ```

4. Run the app from the project root:

   ```r
   shiny::runApp("06_DASHBOARD")
   ```

   Or click **Run App** while `app.R` is open. The app expects the original relative folder structure (`01_DATA`, `04_ANALYSIS`, and `06_DASHBOARD`) to remain intact.

## Views

- **Overview:** date-filtered orders, merchandise sales, average review score, recorded payment total, monthly order/sales trends, category sales, payment methods, and review scores.
- **Seller funnel:** qualified leads, closed deals, lead-source conversion, deal segments, and distinct deal sellers matched to D1 seller IDs.
- **PSA CPI:** Table 14 history and the twelve-month forecast with 95% prediction intervals from `04_ANALYSIS`.
- **D4 validation:** invoice, unit, and signed sales trends plus top product descriptions. This dataset remains separate from Olist and PSA.

## Measure definitions

- Olist **merchandise sales** = sum of item `price` in BRL. Freight is displayed separately.
- **Recorded payment value** = sum of payment rows. Split payments are included, so the payment-type order counts can overlap.
- **Average review score** in the KPI uses review records for the filtered Olist order period.
- **Seller match** = distinct seller IDs in Olist closed deals that also exist in the D1 sellers table, divided by distinct deal seller IDs. It measures a key match, not commercial performance.
- D4 **net line value** = `Quantity × Price`; returned/canceled lines can contribute negative values. The source workbook currency is retained.

The dashboard deliberately keeps the Philippine CPI, Brazilian Olist marketplace, and UCI Online Retail II observations in separate views because they do not share a common population or unit of analysis.
