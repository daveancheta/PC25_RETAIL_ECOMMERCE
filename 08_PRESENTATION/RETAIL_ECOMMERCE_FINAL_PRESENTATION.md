---
title: "Retail and E-commerce Analytics"
subtitle: "Findings from Olist, PSA CPI, and Online Retail II"
author: "Student Project"
date: "December 2026"
output:
  powerpoint_presentation:
    slide_level: 2
    toc: false
    number_sections: false
    fig_width: 9.2
    fig_height: 5.0
    keep_md: true
---



## Project question

How can marketplace order data and economic context help retailers understand sales, customer experience, and planning risks?

This project analyzes Olist's Brazilian marketplace, PSA's Philippine CPI series, and a separate Online Retail II validation dataset. The sources remain separate because they describe different populations and units.

## Data and method

- Olist primary tables: orders, item lines, payments, reviews, products, customers, sellers, and categories.
- Olist supplementary data: 8,000 qualified marketing leads and 842 closed deals.
- PSA Table 14: 395 monthly year-on-year CPI observations from January 1994 to November 2026.
- Online Retail II: 525,461 rows (2009–2010) and 541,910 rows (2010–2011), used only for a separate validation view.

The analyses include descriptive summaries, a Welch test of review scores by delivery timing, linear and logistic regression, an ANCOVA slope check, and chronological CPI forecast evaluation.

I aggregate item and payment rows to the order level before joining, so multi-item and split-payment orders do not multiply totals.

## Olist contains 99,441 distinct orders

| Measure | Result |
|---|---:|
| Distinct orders | 99,441 |
| Merchandise item price | R$13,591,643.70 |
| Freight charges | R$2,251,909.54 |
| Recorded payment value | R$16,008,872.12 |
| Average observed review | 4.09 / 5 |

## Orders vary over the source period

![](../05_VISUALIZATIONS/monthly_orders.png){width=95%}

## Product demand is concentrated

The most frequent category is **bed_bath_table**, with **11,115 item lines**. Category line volume is not the same measure as revenue.

![](../05_VISUALIZATIONS/top_categories.png){width=95%}

## Credit card is the leading payment method

Credit card appears on **76,505 orders** and boleto on 19,784. Method-level counts overlap when a customer uses more than one method for an order.

![](../05_VISUALIZATIONS/payment_methods.png){width=95%}

## Late delivery is associated with lower reviews

- Late deliveries: mean score 2.57.
- On-time deliveries: mean score 4.29.
- Welch two-sample t(8,308.1) = -89.38, p < 0.001.

I reject equal group means for the reviewed delivered orders with both delivery dates. The difference is an association, not proof that lateness alone caused the lower score.

![](../05_VISUALIZATIONS/review_on_time_late.png){width=95%}

## Payment regression largely reflects arithmetic

The simple model's item-price coefficient is 1.038 with R-squared 0.9658. In the multiple model, item price is 0.998 and freight is 0.930; R-squared is 0.9726.

Payment totals largely comprise item prices and freight. The high fit is expected from that construction and should not be treated as causal evidence.

## Delivery prediction is close to chance

The chronological holdout set contains 19,641 orders and is 99.0% delivered. At a 0.50 threshold, AUC is **0.501**, accuracy 99.01%, sensitivity 100.0%, and specificity 0.0%.

The majority-class rule already reaches 99% accuracy. The model does not distinguish unfinished orders and should not be used operationally in its current form.

## Category price slopes differ

ANCOVA compared item price across five high-volume product categories while adjusting for freight. The category-by-freight interaction was significant: F(4, 45,577) = 151.97, p < 0.001.

The equal-slope assumption for standard ANCOVA fails. A category-specific interaction model is more appropriate, with order clustering considered because multiple item lines can belong to one order.

## CPI forecast improves on the benchmark

The seasonal ARIMA model's final-36-month test RMSE was 2.21 percentage points, compared with 3.98 for seasonal naive.

December 2026 forecast: **6.87%**, with a 95% prediction interval of **5.89% to 7.85%**. The interval widens with forecast horizon; this is not an official PSA projection.

![](../05_VISUALIZATIONS/cpi_forecast.png){width=95%}

## Recommendations for retail teams

1. Monitor delivery timeliness alongside reviews and investigate carrier/seller bottlenecks before changing service policies.
2. Use category demand counts as one input to inventory monitoring, with a current-data refresh before acting.
3. Keep card checkout reliable while maintaining alternate methods. Split-payment counts overlap.
4. Do not deploy the current delivery classifier. Improve order-time features and address class imbalance first.
5. Use CPI forecasts as scenario ranges for planning, not fixed targets.

## Data limits and responsible use

The Olist data are observational, historical, and marketplace-specific. Review and delivery fields are incomplete; 261,831 geolocation rows are exact duplicates. Payment regression uses components of its own outcome. The delivery status is highly imbalanced, and ANCOVA's equal-slope condition fails. PSA CPI measures the Philippines and was not joined to Brazilian orders. Customer and location identifiers should be kept private and only aggregated outputs shared.

## Sources

- Olist Brazilian E-Commerce Public Dataset. [Kaggle dataset page](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
- Online Retail II. [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii). Used separately as validation data.
- Philippine Statistics Authority. Table 14, *Statistical Tables on November 2026 CPI for All Income Households (2018=100)*, supplied workbook.
- Project analysis outputs: `04_ANALYSIS/`; figures: `05_VISUALIZATIONS/`.
