# Retail and E-commerce Analytics

A student data analysis project exploring Brazilian marketplace activity, seller acquisition, Philippine inflation, and a separate online retail dataset. The project includes data preparation, statistical analysis, visualizations, a written report, a presentation, and an interactive Shiny dashboard.

## Project members

Add the project team members' names here:

- Member 1: **[Ancheta, Heaven Dave Q.]**
- Member 2: **[Calubad, Christian L.]**
- Member 3: **[De Vera, Jhan Nichol G.]**
- Member 2: **[Go, Julius Adrian V.]**

## Dashboard preview and purpose

The Shiny dashboard brings together summarized views of the project's data. It is designed for interactive exploration; the analysis report and presentation provide the fuller statistical context and findings.

### How to run

1. Install [R](https://cran.r-project.org/) and [RStudio](https://posit.co/download/rstudio-desktop/).
2. Open `PC25_RETAIL_ECOMMERCE.Rproj` in RStudio.
3. Install the required packages once, if needed:

   ```r
   install.packages(c("shiny", "tidyverse", "lubridate", "readxl", "janitor", "plotly"))
   ```

4. From the project root, run:

   ```r
   shiny::runApp("06_DASHBOARD")
   ```

Keep the project folders in their current locations. The dashboard reads files from `01_DATA` and `04_ANALYSIS` using relative paths.

## How to use the dashboard

- **Overview:** Choose a purchase date range to filter Olist order metrics and charts. Select a product category to focus the category sales chart. Hover over charts for details.
- **Seller funnel:** Explore qualified leads by origin, closed deals by business segment, and how many deal seller IDs match the Olist seller table.
- **PSA CPI:** Review the historical Philippine CPI year-on-year series and its twelve-month forecast. Forecast shading shows prediction intervals; the forecast is an analysis result, not an official PSA projection.
- **D4 validation:** Explore the Online Retail II validation workbook's monthly invoices, units, and net line value, along with its leading product descriptions. Returns can produce negative net values.

The Olist, Philippine CPI, and Online Retail II views describe different populations and units, so the dashboard keeps them separate. Olist monetary values are in Brazilian reais (BRL); the D4 workbook retains its source currency.

## Datasets and sources

- **Olist Brazilian E-Commerce Public Dataset** — primary marketplace data and supplementary seller lead/deal data: [Kaggle dataset page](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Primary CSVs are in `01_DATA/D1_PRIMARY`; lead and closed-deal CSVs are in `01_DATA/D2_SUPPLEMENTARY`.
- **Online Retail II** — separate transaction dataset used for validation: [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii). The supplied workbook is in `01_DATA/D4_VALIDATION`.
- **Philippine CPI** — PSA Table 14, *Statistical Tables on November 2026 CPI for All Income Households (2018=100)*. The supplied workbook is in `01_DATA/D3_TIME_SERIES`; the analyzed series is reshaped in `04_ANALYSIS`.

Dataset terms and access requirements are set by their respective publishers. The project folder does not record the Olist download date or license acceptance details.

## Project structure

| Folder | Contents |
| --- | --- |
| `01_DATA/` | Source workbooks, CSVs, and import scripts, organized by dataset |
| `02_CLEANED_DATA/` | Cleaned data used in the project |
| `03_R_SCRIPTS/` | Project data preparation scripts |
| `04_ANALYSIS/` | Analysis script and exported tables, metrics, and forecast data |
| `05_VISUALIZATIONS/` | Analysis charts |
| `06_DASHBOARD/` | Shiny application and dashboard-specific instructions |
| `07_REPORT/` | Final written report source |
| `08_PRESENTATION/` | Final presentation source and rendered materials |
| `09_DOCUMENTATION/` | Project documentation and analysis notes |

## Notes on interpretation

The Olist dataset is historical and observational. Its results describe recorded activity and associations; they do not establish causation. The Philippine CPI series is national economic context, not a measure of Olist customers or costs. See `07_REPORT/final_report.Rmd` and `09_DOCUMENTATION/PROJECT_DOCUMENTATION.md` for methods, variable definitions, and limitations.
