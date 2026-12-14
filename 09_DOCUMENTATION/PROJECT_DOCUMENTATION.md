# Retail E-commerce Data Analysis Project

**Project documentation and analysis plan**  
**Status:** Data files and initial import scripts are present; analysis results are to be completed.  
**Project folder:** `PC25_RETAIL_ECOMMERCE`

## 1. Project overview

This project studies retail and e-commerce data to describe orders, sales, products, payments, reviews, and delivery outcomes. It combines the Brazilian Olist marketplace dataset with a monthly Consumer Price Index (CPI) series published by the Philippine Statistics Authority (PSA). The work covers data preparation, exploratory analysis, hypothesis testing, linear and logistic regression, ANCOVA, time-series forecasting, and practical recommendations.

The report should distinguish descriptive associations from causal claims. Models can identify relationships in the available data, but this observational project does not establish that one factor caused another.

## 2. Research questions

1. How many orders are represented, and what are the total sales and popular product categories?
2. Which payment methods are used, and how do review scores vary across relevant groups?
3. Are average review scores different between two selected groups of orders?
4. How well do product price and freight value explain payment value?
5. Can order characteristics predict whether an order is delivered?
6. Do selected product groups differ in average price after accounting for another numerical variable?
7. What does the PSA monthly year-on-year CPI series show, and what values does a forecasting model project?
8. What actions can retail or e-commerce stakeholders reasonably take from the findings?

## 3. Data sources and files

### 3.1 Olist marketplace data

The primary files are stored under `01_DATA/D1_PRIMARY`. They are the Olist Brazilian e-commerce public dataset, commonly distributed through Kaggle. The project folder does not currently include a source URL or download record; add the exact source page, access date, and license/attribution details used by the team before final submission.

| File | Rows in supplied CSV | Variables / meaning |
|---|---:|---|
| `olist_orders_dataset.csv` | 99,441 | `order_id` order key; `customer_id` customer key; `order_status` lifecycle status; purchase, approval, carrier handoff, delivery, and estimated delivery timestamps. |
| `olist_order_items_dataset.csv` | 112,650 | Order and item keys; `product_id`, `seller_id`; item sequence; shipping limit timestamp; item price and freight value. One row is an item within an order. |
| `olist_order_payments_dataset.csv` | 103,886 | Order key; payment sequence; payment type; installment count; payment value. An order can have multiple payment rows. |
| `olist_order_reviews_dataset.csv` | 104,164 | Review and order keys; score; title/message; creation and response timestamps. An order may have multiple review records. |
| `olist_customers_dataset.csv` | 99,441 | Customer and customer-order keys; postal code prefix; city and state. The customer-order key identifies a customer record associated with an order. |
| `olist_products_dataset.csv` | 32,951 | Product key; original category label; name/description/photo dimensions and weight fields. |
| `olist_sellers_dataset.csv` | 3,095 | Seller key; postal code prefix; city and state. |
| `olist_geolocation_dataset.csv` | 1,000,163 | Postal code prefix, latitude, longitude, city, and state. Postal prefixes can repeat. |
| `product_category_name_translation.csv` | 71 | Portuguese product category name and its English translation. |

The row counts above count data records (excluding the header). Variable names should be checked against the CSV headers when writing the final codebook. Monetary values are in Brazilian reais (BRL) in the source dataset.

### 3.2 Supplementary Olist marketing data

Files are in `01_DATA/D2_SUPPLEMENTARY` and provide context on sellers acquired through Olist's marketing funnel. They are not order-level sales data and should not be merged into order analyses without a justified key and research question.

| File | Rows | Main fields |
|---|---:|---|
| `olist_marketing_qualified_leads_dataset.csv` | 8,000 | Qualified lead identifier, first contact date, landing-page identifier, and origin/source. |
| `olist_closed_deals_dataset.csv` | 842 | Seller identifier, lead identifier, business profile/category, location, declared monthly revenue and order range, and deal/qualification timestamps. |

Confirm exact field names from the file headers before presenting a complete variable dictionary.

### 3.3 PSA CPI data

The workbook in `01_DATA/D3_TIME_SERIES` is titled *Statistical Tables on November 2026 CPI for All Income Households (2018=100)*. Script `03_psa_import.R` intends to import Table 14, described in the project plan as monthly year-on-year CPI percentage data. Verify the sheet name and table definition in the workbook. Record the exact PSA publication URL, table title, population/geographic coverage, reference period, units, and access date in the final report. The import script currently specifies sheet name `table 14`; it first needs to be checked against the workbook's actual sheet names.

### 3.4 Validation dataset

`01_DATA/D4_VALIDATION/online_retail_II.xlsx` contains two sheets imported by `04_validation_import.R` (`Year 2009-2010` and `Year 2010-2011`). This is a separate retail transaction dataset for validation or supplementary analysis, not the main Olist order dataset. Document its publisher, license, sheet dimensions, and variable definitions if it is used in reported results.

## 4. Data preparation and quality

The initial Olist import script is `03_R_SCRIPTS/01_data_import.R`. It loads orders, order items, customers, payments, reviews, products, and sellers; inspects structures and missingness; parses the order purchase timestamp; and writes `02_CLEANED_DATA/clean_orders.csv` after retaining distinct, non-missing `order_id` values.

The supplied `clean_orders.csv` has 99,441 data rows and 8 columns. The order-level deduplication rule is appropriate only if each order should occur once. Before analysis, verify that this rule removed no legitimate records and that the output is reproducible from the raw file.

Complete and report these checks for every dataset actually used:

- Dimensions (rows and columns), column types, and a data dictionary.
- Missing count and percentage by variable; explain whether missing means unknown, not applicable, or not recorded.
- Exact duplicate rows and duplicate key values. Distinguish legitimate repeated item/payment/review rows from accidental duplicates.
- Invalid values, inconsistent category labels, impossible timestamps, and unexpected numeric ranges.
- Join cardinality and unmatched keys when combining order, item, payment, review, product, and customer tables.
- Cleaning decisions, including any filtering, recoding, imputation, aggregation, or exclusions, with rationale.

Do not interpret blank delivery timestamps on canceled or unavailable orders automatically as data errors. Likewise, do not count item rows or payment rows as unique orders. For sales, specify whether “sales” means item price only or item price plus freight, and avoid double-counting orders with multiple items or payments. A recommended order-level paid total is the sum of payment values per order; a recommended merchandise total is the sum of item prices per order. State which measure is used.

## 5. Exploratory data analysis

Use the cleaned/validated tables and document denominators and aggregation level for each result.

1. **Order volume:** Count distinct `order_id`; summarize status and purchase dates.
2. **Sales:** Report a clearly defined total and time period. Aggregate item and payment tables to order level before joining to prevent row multiplication.
3. **Product categories:** Join products to items and the category translation table. Rank categories by item count and, separately, revenue where useful. Identify untranslated/missing categories.
4. **Payment methods:** Summarize payment row counts, distinct orders, payment value, and installment patterns by method. A split payment may put one order in multiple methods.
5. **Customer reviews:** Describe score distribution and missing review text. Analyze scores at review level or aggregate by order, stating which. Avoid treating multiple reviews for one order as independent without checking.
6. **Visualizations:** Include labeled charts such as monthly order/sales trend, category ranking, payment mix, review score distribution, and delivery-time or price distributions. Include units, sample sizes, and readable date/category labels.

**Results to enter:** distinct orders = [ ]; sales definition and total = [ ]; leading categories = [ ]; most common payment method = [ ]; review summary = [ ].

## 6. Hypothesis test: review scores between two groups

Select a defensible two-group comparison, for example delivered versus canceled orders only if the review data and group definitions support it. Define the unit of analysis and how reviews are linked to the groups.

- **Null hypothesis (H0):** The population mean review score is equal in group 1 and group 2.
- **Alternative hypothesis (H1):** The population mean review score differs between group 1 and group 2.
- **Suggested test:** Welch two-sample t-test for independent groups when comparing means without assuming equal variances. Review scores are ordinal and bounded; report group distributions and consider a Mann–Whitney test or an ordinal model as a sensitivity analysis.
- **Report:** group sample sizes, means/standard deviations (and medians/interquartile ranges), test statistic, degrees of freedom where applicable, p-value, confidence interval, and a practical effect size.

Choose the significance threshold before examining the result (commonly α = 0.05). A small p-value is evidence against equal means under the test assumptions; it does not measure the size or business importance of the difference and does not imply causation.

**Result:** [test, estimate, confidence interval, p-value, interpretation].

## 7. Linear regression

### 7.1 Simple regression

A suitable order-level outcome is total payment value. Use freight value as one predictor, or use product price as the predictor, after aggregating item and payment data to one row per order. State the exact definition of the outcome and predictor.

Model form: `payment_total_i = β0 + β1 × predictor_i + ε_i`.

Interpret β1 as the estimated average change in payment total associated with a one-unit increase in the predictor. Report units (BRL), coefficient, uncertainty interval, p-value, R-squared, sample size, and limitations. The relationship is descriptive, not causal.

### 7.2 Multiple regression

Model form: `payment_total_i = β0 + β1 × item_price_total_i + β2 × freight_total_i + ε_i`.

Interpret each slope as the association with payment total while holding the other included predictor constant. Since the payment total may be composed directly from item price and freight, this model may be partly accounting identity rather than a useful explanatory model. Check the dataset's payment definitions and consider an alternative outcome or clearly frame the model as a consistency/association analysis.

**Results:** [model formula, coefficients, intervals, p-values, R-squared, N, interpretation].

## 8. Diagnostics and data ethics

For linear models, inspect residual-versus-fitted and Q–Q plots, residual spread, influential observations, leverage, and multicollinearity. Check whether functional form is plausible. Use robust standard errors or transformations where justified, and explain their effect. Identify unusual orders for investigation; do not remove them solely because they are inconvenient.

Discuss coverage and measurement limitations: the Olist data represent a particular Brazilian marketplace and historical period; order statuses and timestamps can be incomplete; review scores are ordinal and selectively observed; repeated table records can complicate aggregation; and reported associations may be confounded. The PSA CPI series measures a different population, economy, and time period and should not be joined to Olist order records as if they shared observational units.

Treat customer identifiers and location fields as sensitive data. Use only the detail needed for analysis, do not attempt to identify individuals, restrict access to raw files, avoid publishing row-level records or precise location traces, and present aggregated results. Remove direct identifiers from analysis extracts when they are not needed.

## 9. Logistic regression: delivery outcome

Create a binary outcome at order level. One option is `delivered = 1` for delivered orders and `delivered = 0` for a carefully defined comparison set. Exclude or separately analyze statuses where delivery is not meaningfully observed (such as canceled or unavailable); document the choice to avoid labeling all non-delivered statuses as equivalent.

Choose predictors available at the intended prediction time. Do not use actual delivery timestamps or other information only known after delivery if the goal is to predict delivery prospectively. Candidate predictors may include order purchase period, item count, order value, freight, and customer/seller region, subject to leakage and missingness checks.

Report coefficients as log-odds or exponentiated odds ratios with confidence intervals. Evaluate discrimination (ROC AUC), calibration, and a confusion matrix at a stated threshold; compare against a simple baseline and account for class imbalance. Separate training and evaluation data, preferably with a time-based split for prospective prediction. Report the split and any resampling or class weighting.

**Results:** [outcome definition, predictors, N, odds ratios, AUC, calibration, confusion matrix, interpretation].

## 10. ANCOVA

Choose a categorical product group, such as a small set of sufficiently represented product categories; a numerical outcome such as item price; and a meaningful numerical covariate such as freight value or product weight. Explain why adjusting for the covariate answers the research question. Do not use a covariate that is mathematically part of the outcome without discussing the interpretation.

Check independent observations, residual behavior, variance patterns, and homogeneity of regression slopes by testing/inspecting the group-by-covariate interaction. If slopes differ, standard ANCOVA's shared-slope interpretation is not appropriate; model the interaction or use another approach. Report adjusted group means, uncertainty intervals, the group effect, covariate effect, and effect size. Address multiple comparisons if comparing many categories.

**Results:** [groups, outcome, covariate, assumptions, adjusted means, test, p-value, interpretation].

## 11. PSA CPI time-series forecasting

Convert Table 14 into a tidy monthly series with one observation per month and a numeric year-on-year CPI percentage. Preserve the source's period and labeling; verify values against the workbook and record any revisions or missing months. Plot the series, identify trend, recurring seasonal patterns (if any), and unusual periods. A year-on-year percentage series may already suppress much of the annual seasonal pattern, so do not assume seasonality without evidence.

Use a chronological training/test split. Compare a simple benchmark with a suitable model (for example, seasonal naïve, ETS, or ARIMA, selected after inspecting the series). Check residual autocorrelation and report test-set forecast errors. Refit the selected model on all observed data only after evaluation, then provide a stated forecast horizon with prediction intervals. Explain that uncertainty widens with horizon and that unexpected economic or policy changes are not captured by historical patterns.

**Results:** [period covered, model, test period, error metrics, forecast table/plot, prediction intervals, interpretation].

## 12. Integrated findings and recommendations

Synthesize results across the Olist order data and PSA CPI series while keeping their distinct populations and purposes clear. Recommendations should point to a measured result and state its practical limit. Potential areas include inventory/category planning, payment experience, delivery operations, and review monitoring, but include only actions supported by completed analyses.

| Finding | Evidence | Recommended action | Limitation |
|---|---|---|---|
| [Finding 1] | [Metric/chart/model result] | [Action] | [Scope/uncertainty] |
| [Finding 2] | [Metric/chart/model result] | [Action] | [Scope/uncertainty] |
| [Finding 3] | [Metric/chart/model result] | [Action] | [Scope/uncertainty] |

## 13. Reproducibility and project files

- Raw data: `01_DATA/`
- Cleaned data: `02_CLEANED_DATA/`
- R scripts: `03_R_SCRIPTS/`
- Analysis outputs: `04_ANALYSIS/`
- Visualizations: `05_VISUALIZATIONS/`
- Dashboard: `06_DASHBOARD/`
- Report: `07_REPORT/`
- Presentation: `08_PRESENTATION/`
- Documentation: `09_DOCUMENTATION/`

Record R version, package versions, data source URLs/access dates, random seeds, and script run order in the final submission. Keep raw files unchanged and make cleaning steps reproducible in scripts. The existing import scripts are starting points; update them to match actual sheet names and chosen analysis decisions.

## 14. Completion checklist

- [ ] Add exact source URLs, access dates, attribution, and licenses.
- [ ] Confirm dimensions, variable types, missingness, duplicates, and key uniqueness for every used file.
- [ ] Complete a full variable dictionary from actual headers.
- [ ] Resolve the PSA Table 14 worksheet name and validate monthly observations.
- [ ] Define order, sales, payment, review, and delivery units consistently.
- [ ] Produce and interpret EDA charts and summary metrics.
- [ ] Run and report the selected hypothesis test and models.
- [ ] Include diagnostics, prediction evaluation, uncertainty, ethics, and limitations.
- [ ] Link each recommendation to a result and state its scope.
