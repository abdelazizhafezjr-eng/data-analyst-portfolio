-- Project 2: SaaS Subscription Churn & Cohort Retention
-- Step 1: Data Cleaning & Standardization (PostgreSQL / DuckDB compatible)

CREATE OR REPLACE TABLE clean_saas_subscriptions AS
WITH normalized AS (
    SELECT
        TRIM(account_id) AS account_id,
        signup_month,
        CAST(active_months AS INTEGER) AS active_months,
        -- Standardize inconsistent casing and trailing spaces (" pro " -> "Pro")
        INITCAP(TRIM(plan_name)) AS plan_name,
        CAST(mrr_usd AS DECIMAL(10, 2)) AS mrr_usd,
        TRIM(acquisition_channel) AS acquisition_channel,
        TRIM(company_segment) AS company_segment,
        CAST(is_churned AS INTEGER) AS is_churned,
        NULLIF(TRIM(churn_month), '') AS churn_month,
        CASE
            WHEN CAST(is_churned AS INTEGER) = 1 AND (cancel_reason IS NULL OR TRIM(cancel_reason) = '')
                THEN 'Unspecified'
            ELSE NULLIF(TRIM(cancel_reason), '')
        END AS cancel_reason,
        CAST(NULLIF(TRIM(avg_weekly_logins), '') AS INTEGER) AS avg_weekly_logins,
        CASE WHEN UPPER(TRIM(onboarding_completed)) = 'YES' THEN 1 ELSE 0 END AS onboarding_completed,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(account_id)
            ORDER BY CAST(active_months AS INTEGER) DESC, CAST(mrr_usd AS DECIMAL(10, 2)) DESC
        ) AS rn
    FROM raw_saas_subscriptions
    WHERE
        -- Exclude internal QA/test accounts and negative refund test adjustments
        UPPER(TRIM(account_id)) NOT LIKE 'TEST-%'
        AND UPPER(TRIM(account_id)) NOT LIKE 'QA-%'
        AND CAST(mrr_usd AS DECIMAL(10, 2)) > 0
)
SELECT
    account_id,
    signup_month,
    active_months,
    plan_name,
    mrr_usd,
    acquisition_channel,
    company_segment,
    is_churned,
    churn_month,
    cancel_reason,
    -- Impute missing weekly logins using the plan median (fallback 2)
    COALESCE(
        avg_weekly_logins,
        CAST(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY avg_weekly_logins)
             OVER (PARTITION BY plan_name) AS INTEGER),
        2
    ) AS avg_weekly_logins,
    onboarding_completed
FROM normalized
WHERE rn = 1;
