-- Project 3: Retail Customer RFM Segmentation & Profit Margin Analysis
-- Compatible with PostgreSQL / DuckDB / BigQuery (adjust NTILE/DATE_DIFF syntax per engine)

-- 1. Clean raw retail transactions (exclude returns, guest checkouts, and duplicates)
WITH deduplicated AS (
    SELECT DISTINCT
        TRIM(order_id) AS order_id,
        TRIM(customer_id) AS customer_id,
        COALESCE(
            TRY_STRPTIME(TRIM(order_date), '%Y-%m-%d'),
            TRY_STRPTIME(TRIM(order_date), '%m/%d/%Y')
        )::DATE AS order_date,
        TRIM(category) AS category,
        TRIM(region) AS region,
        CAST(quantity AS INTEGER) AS quantity,
        CAST(net_revenue AS DECIMAL(10, 2)) AS net_revenue,
        CAST(gross_profit AS DECIMAL(10, 2)) AS gross_profit
    FROM raw_retail_transactions
    WHERE TRIM(order_status) = 'Completed'
      AND quantity > 0
      AND customer_id IS NOT NULL
      AND TRIM(customer_id) <> ''
),

-- 2. Aggregate customer-level Recency, Frequency, and Monetary metrics
customer_rfm AS (
    SELECT
        customer_id,
        DATE '2025-12-31' - MAX(order_date) AS recency_days,
        COUNT(DISTINCT order_id) AS frequency,
        ROUND(SUM(net_revenue), 2) AS monetary
    FROM deduplicated
    GROUP BY customer_id
),

-- 3. Assign quintile scores (1-5) where 5 is best
rfm_scored AS (
    SELECT
        customer_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC, monetary ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
),

-- 4. Map RFM scores to actionable business segments
segmented AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN f_score >= 3 AND m_score >= 3 AND r_score >= 3 THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score <= 3 THEN 'Recent / Potential'
            WHEN r_score <= 2 AND f_score >= 3 THEN 'At Risk'
            ELSE 'Hibernating / Lost'
        END AS rfm_segment
    FROM rfm_scored
)

SELECT
    rfm_segment,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS customer_share_pct,
    ROUND(SUM(monetary), 2) AS segment_revenue,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_share_pct,
    ROUND(AVG(recency_days), 0) AS avg_recency_days,
    ROUND(AVG(frequency), 1) AS avg_orders
FROM segmented
GROUP BY rfm_segment
ORDER BY segment_revenue DESC;
