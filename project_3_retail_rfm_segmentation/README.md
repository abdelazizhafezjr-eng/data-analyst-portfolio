# Retail E-Commerce RFM Customer Segmentation & Margin Analysis

## Business Context
An online multi-category retailer saw steady order volume (`4,110` completed orders) but wanted to stop sending blanket 15%–25% discount codes to every shopper. The marketing team needed a data-driven **RFM segmentation (Recency, Frequency, Monetary)** and a **category profitability audit** to focus promos where they actually protect margin.

## Dataset & Data Cleaning
- **Raw Transactions:** [raw_retail_transactions.csv](data/raw/raw_retail_transactions.csv) (`4,275` rows)
- **Cleaned Orders:** [clean_retail_transactions.csv](data/clean/clean_retail_transactions.csv) (`4,110` valid orders across `850` customers)
- **RFM Output:** [customer_rfm_segments.csv](data/clean/customer_rfm_segments.csv)
- **Cleaning Steps** ([sql/rfm_segmentation.sql](sql/rfm_segmentation.sql) & [excel/power_query_cleaning.pq](excel/power_query_cleaning.pq)):
  - Excluded `65` cancelled/returned orders with negative quantities and `35` anonymous guest checkouts lacking `customer_id`.
  - Standardized mixed date formats (`YYYY-MM-DD` and `MM/DD/YYYY`), trimmed trailing spaces in `category`, and deduplicated duplicate order lines.

## Key Findings
1. **Strong Pareto Effect:** **Champions (`243` customers, `28.6%` of buyers)** generated **`$360,308.50` (`61.6%` of total Net Revenue)** with an average recency of just `10` days. Combined with **Loyal Customers (`180` buyers, `$108,100.52`)**, the top `49.8%` of buyers drive **`80.1%` of revenue**.
2. **Volume ≠ Profit:** **Electronics** led revenue at **`$220,042.23`** (`803` orders) but earned the lowest gross margin (**`18.2%`**). Meanwhile, **Beauty & Care (`51.0%` margin)** and **Apparel (`42.4%` margin)** generated **`$60,442.52`** combined profit on `$131,577.40` revenue.
3. **High-Value Win-Back Pool:** **`48` At-Risk buyers** (`5.6%` of customers, `$25,041.17` historical spend) haven't purchased in an average of **`92` days**—making them the highest-ROI win-back target.

## Business Recommendations
1. **Stop Blanket Discounts for Champions:** Replace margin-eroding promo codes for the `243` Champions with VIP early access and loyalty perks.
2. **Bundle High-Margin Categories at Checkout:** Cross-sell Apparel and Beauty & Care accessories on Electronics orders to lift blended margin above `30%`.
3. **Automate a 90-Day At-Risk Win-Back Flow:** Send a targeted 15% offer to the `48` At-Risk buyers before they cross into the `361`-customer Hibernating tier.

## Project Files
- SQL RFM Query: [rfm_segmentation.sql](sql/rfm_segmentation.sql)
- Excel Power Query M Script: [power_query_cleaning.pq](excel/power_query_cleaning.pq)
- Interactive Dashboard: [rfm_executive_dashboard.html](dashboard/rfm_executive_dashboard.html)
