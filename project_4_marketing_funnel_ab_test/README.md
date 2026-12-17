# Marketing Funnel & 1-Page Checkout A/B Test Analysis

## Business Context
An e-commerce product team tested a new **1-Page Express Checkout (`Treatment`)** against the existing **3-Step Checkout (`Control`)** over 45 days. Alongside evaluating the experiment, growth leadership asked which paid marketing channels were actually profitable on first-order revenue.

## Experiment Hygiene & Data Cleaning
- **Raw Session Logs:** [raw_ab_test_sessions.csv](data/raw/raw_ab_test_sessions.csv) (`12,400` rows) & [channel_spend.csv](data/raw/channel_spend.csv)
- **Clean Dataset:** [clean_ab_test_sessions.csv](data/clean/clean_ab_test_sessions.csv) (`12,000` clean sessions)
- **Integrity Checks** ([sql/funnel_and_srm_check.sql](sql/funnel_and_srm_check.sql) & [python/ab_test_analysis.py](python/ab_test_analysis.py)):
  - Removed `85` bot/automated QA rows (`is_bot_flag = 1`).
  - Detected and removed `70` users (`140` sessions) assigned to **both** Control and Treatment (cross-variant contamination).
  - Deduplicated double-click sessions and standardized `experiment_group` casing.

## Key Statistical Findings (Two-Proportion Z-Test)
1. **Overall Checkout Lift Is Highly Significant:** Overall purchase conversion rose from **`10.67%`** (`646 / 6,056`) to **`14.60%`** (`868 / 5,944`)—a **`+3.94 pp`** absolute lift (`+36.9%` relative, `95% CI [2.75, 5.12] pp`, `z = 6.49`, `p = 8.50e-11`).
2. **Mobile Drives the Win; Desktop Does Not:**
   - **Mobile:** `8.89%` → `14.12%` (**`+5.23 pp`**, `z = 7.10`, `p = 1.30e-12`).
   - **Desktop:** `13.73%` → `15.37%` (`+1.64 pp`, `95% CI [-0.42, 3.69] pp`, `z = 1.56`, **`p = 0.118`** — *not* statistically significant).
3. **Paid Social Is Underwater on First Purchase:** **Paid Social** spent `$48,500` (`51%` of total ad spend) for `$47,909.39` revenue (**`0.99x` ROAS**, **`$112.01` CAC**), while **Email (`11.10x` ROAS, `$10.11` CAC)** and **Organic (`9.07x` ROAS, `$12.61` CAC)** converted far better.

## Recommendations
1. **Ship 1-Page Checkout to 100% of Mobile Traffic Immediately:** Captures the `5.23 pp` conversion gain without waiting on Desktop redesigns.
2. **Keep Testing Desktop Checkout Separately:** Avoid assuming mobile UX gains transfer equally to desktop—test trust badges or payment-method placement for Desktop users.
3. **Pause Low-Performing Paid Social Ad Sets & Shift 20% Budget to Email/Lifecycle:** Reallocate `$10K` from sub-1.0x Paid Social campaigns into cart-abandonment Email flows and high-intent Search keywords.

## Project Files
- SQL Funnel & ROAS Queries: [funnel_and_srm_check.sql](sql/funnel_and_srm_check.sql)
- Python Statistical Test: [ab_test_analysis.py](python/ab_test_analysis.py)
- Interactive Dashboard: [marketing_ab_dashboard.html](dashboard/marketing_ab_dashboard.html)
