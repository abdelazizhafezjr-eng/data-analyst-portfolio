-- Project 4: Marketing Funnel, Experiment Contamination Check & Channel ROAS
-- Compatible with PostgreSQL / DuckDB

-- 1. Clean raw sessions: drop bots, mixed-assignment users, and duplicate click rows
WITH contaminated_users AS (
    SELECT user_id
    FROM raw_ab_test_sessions
    WHERE is_bot_flag = 0
    GROUP BY user_id
    HAVING COUNT(DISTINCT INITCAP(TRIM(experiment_group))) > 1
),
clean_sessions AS (
    SELECT DISTINCT
        TRIM(r.session_id) AS session_id,
        TRIM(r.user_id) AS user_id,
        CAST(r.session_date AS DATE) AS session_date,
        INITCAP(TRIM(r.experiment_group)) AS experiment_group,
        TRIM(r.device_type) AS device_type,
        TRIM(r.utm_source) AS utm_source,
        r.viewed_cart,
        r.started_checkout,
        r.completed_purchase,
        CAST(r.order_value_usd AS DECIMAL(10, 2)) AS order_value_usd
    FROM raw_ab_test_sessions r
    LEFT JOIN contaminated_users cu ON TRIM(r.user_id) = cu.user_id
    WHERE r.is_bot_flag = 0
      AND cu.user_id IS NULL
)

-- 2. Funnel conversion by Experiment Group & Device
SELECT
    experiment_group,
    device_type,
    COUNT(*) AS sessions,
    SUM(viewed_cart) AS cart_views,
    SUM(started_checkout) AS checkouts_started,
    SUM(completed_purchase) AS purchases,
    ROUND(100.0 * SUM(completed_purchase) / COUNT(*), 2) AS conversion_rate_pct,
    ROUND(SUM(order_value_usd), 2) AS total_revenue
FROM clean_sessions
GROUP BY experiment_group, device_type
ORDER BY device_type, experiment_group;

-- 3. Marketing Channel Unit Economics (CAC & ROAS)
SELECT
    s.utm_source,
    COUNT(*) AS sessions,
    SUM(s.completed_purchase) AS purchases,
    ROUND(100.0 * SUM(s.completed_purchase) / COUNT(*), 2) AS conv_rate_pct,
    ROUND(SUM(s.order_value_usd), 2) AS revenue_usd,
    c.ad_spend_usd,
    ROUND(SUM(s.order_value_usd) / NULLIF(c.ad_spend_usd, 0), 2) AS roas,
    ROUND(c.ad_spend_usd / NULLIF(SUM(s.completed_purchase), 0), 2) AS cac_usd
FROM clean_sessions s
JOIN channel_spend c ON s.utm_source = c.utm_source
GROUP BY s.utm_source, c.ad_spend_usd
ORDER BY roas DESC;
