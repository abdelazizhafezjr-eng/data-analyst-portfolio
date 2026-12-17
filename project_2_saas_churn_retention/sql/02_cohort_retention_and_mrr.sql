-- Project 2: SaaS Subscription Churn & Cohort Retention
-- Step 2: Executive KPIs, Plan/Channel Churn & Monthly Cohort Retention Matrix

-- 1. Overall Logo & MRR Churn Summary
SELECT
    COUNT(*) AS total_accounts,
    SUM(is_churned) AS churned_accounts,
    COUNT(*) - SUM(is_churned) AS active_accounts,
    ROUND(100.0 * SUM(is_churned) / COUNT(*), 1) AS logo_churn_pct,
    SUM(mrr_usd) AS gross_signup_mrr,
    SUM(CASE WHEN is_churned = 0 THEN mrr_usd ELSE 0 END) AS active_mrr,
    SUM(CASE WHEN is_churned = 1 THEN mrr_usd ELSE 0 END) AS churned_mrr,
    ROUND(100.0 * SUM(CASE WHEN is_churned = 1 THEN mrr_usd ELSE 0 END) / SUM(mrr_usd), 1) AS mrr_churn_pct
FROM clean_saas_subscriptions;

-- 2. Onboarding Impact on Churn (Activation Diagnostic)
SELECT
    CASE WHEN onboarding_completed = 1 THEN 'Completed Onboarding' ELSE 'Skipped Onboarding' END AS onboarding_status,
    COUNT(*) AS accounts,
    SUM(is_churned) AS churned_accounts,
    ROUND(100.0 * SUM(is_churned) / COUNT(*), 1) AS churn_rate_pct,
    ROUND(AVG(avg_weekly_logins), 1) AS avg_weekly_logins
FROM clean_saas_subscriptions
GROUP BY onboarding_completed
ORDER BY churn_rate_pct DESC;

-- 3. Churn & Active MRR by Plan Tier
SELECT
    plan_name,
    COUNT(*) AS total_accounts,
    SUM(is_churned) AS churned_accounts,
    ROUND(100.0 * SUM(is_churned) / COUNT(*), 1) AS churn_rate_pct,
    SUM(CASE WHEN is_churned = 0 THEN mrr_usd ELSE 0 END) AS active_mrr
FROM clean_saas_subscriptions
GROUP BY plan_name
ORDER BY active_mrr DESC;

-- 4. Cohort Retention Matrix (Months 0 to 6)
WITH cohort_sizes AS (
    SELECT signup_month, COUNT(*) AS cohort_size
    FROM clean_saas_subscriptions
    GROUP BY signup_month
),
retention_buckets AS (
    SELECT
        s.signup_month,
        c.cohort_size,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 1 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m0_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 2 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m1_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 3 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m2_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 4 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m3_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 5 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m4_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 6 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m5_pct,
        ROUND(100.0 * SUM(CASE WHEN s.active_months >= 7 THEN 1 ELSE 0 END) / c.cohort_size, 1) AS m6_pct
    FROM clean_saas_subscriptions s
    JOIN cohort_sizes c ON s.signup_month = c.signup_month
    GROUP BY s.signup_month, c.cohort_size
)
SELECT *
FROM retention_buckets
ORDER BY signup_month;
