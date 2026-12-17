# SaaS Subscription Churn & Cohort Retention Analysis

## Business Context
A B2B SaaS company noticed revenue growth slowing down despite steady top-of-funnel signups across 2025. Leadership needed to understand **where MRR was leaking**, which customer segments retained best, and what early behaviors separated retained accounts from churned ones.

## Dataset & Data Cleaning
- **Raw Data:** [raw_saas_subscriptions.csv](data/raw/raw_saas_subscriptions.csv) (`2,546` rows)
- **Clean Output:** [clean_saas_subscriptions.csv](data/clean/clean_saas_subscriptions.csv) (`2,480` unique accounts)
- **Data Quality Issues Fixed** ([sql/01_data_cleaning.sql](sql/01_data_cleaning.sql) & [python/churn_analysis.py](python/churn_analysis.py)):
  - Removed internal `TEST-*` and `QA-*` rows plus negative billing refund adjustments.
  - Deduplicated duplicate billing-retry records per `account_id`, keeping the longest active tenure.
  - Standardized inconsistent `plan_name` casing and whitespace (`" pro "` → `"Pro"`).
  - Imputed missing `avg_weekly_logins` using the median per plan tier.

## Key Findings
1. **Revenue vs. Logo Churn Gap:** Overall logo churn was **32.5%** (`805 / 2,480` accounts), while MRR churn was **25.1%** (`$47,695` lost out of `$190,200` gross signup MRR, leaving **`$142,505` active MRR**). Scale accounts retained at **85.7%** (`14.3%` churn) vs. Starter at **58.8%** (`41.2%` churn).
2. **Onboarding Is the #1 Leading Indicator:** Accounts that skipped onboarding churned at **49.4%**, more than **2× higher** than accounts that completed onboarding (**23.6%**).
3. **Early-Month Hazard Window:** Cohort retention drops steepest in **Months 1–2** (typically from `100%` to `~77%–81%` by Month 2) before flattening around `~58%–63%` by Month 6.
4. **Top Cancellation Reasons:** **Low Team Adoption (41.4%)** and **Too Expensive (26.6%)** account for **68.0%** of all churn.
5. **Channel Quality Difference:** **Paid Search** had the highest churn (**37.1%**), whereas **Partner Integration** signups retained best (**28.8%** churn).

## Business Recommendations
1. **Gate Paid Ads & Trigger 14-Day Activation Nudges:** Auto-enroll accounts that miss onboarding milestones by Day 7 into an automated setup walkthrough—closing half the `25.8 pt` onboarding churn gap would save ~100+ accounts.
2. **Shift Paid Search Budget Toward Partner Integrations:** Reallocate lower-intent Paid Search spend toward co-marketing integrations where retention is `8.3` percentage points stronger.
3. **Introduce Annual Starter-to-Pro Upgrade Incentives:** Address price sensitivity (`26.6%` of churn) by offering 2 months free on annual Pro plans for high-login Starter teams.

## Project Files
- SQL Cleaning & Cohort Queries: [01_data_cleaning.sql](sql/01_data_cleaning.sql), [02_cohort_retention_and_mrr.sql](sql/02_cohort_retention_and_mrr.sql)
- Python Pipeline: [churn_analysis.py](python/churn_analysis.py)
- Interactive Dashboard: [saas_churn_dashboard.html](dashboard/saas_churn_dashboard.html)
