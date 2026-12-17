"""
Project 2: SaaS Subscription Churn & Cohort Retention Analysis
Author: Data Analyst Portfolio
Purpose: Clean raw billing/subscription CSVs, audit churn drivers, and build cohort retention tables.
"""

from pathlib import Path
import pandas as pd


def clean_subscriptions(raw_path: Path, clean_path: Path) -> pd.DataFrame:
    df = pd.read_csv(raw_path)

    # 1. Remove internal QA/test rows and negative/zero billing adjustments
    df["account_id"] = df["account_id"].astype(str).str.strip()
    df = df[~df["account_id"].str.upper().str.startswith(("TEST-", "QA-"))].copy()
    df = df[df["mrr_usd"] > 0].copy()

    # 2. Deduplicate billing retry rows keeping the longest tenure
    df = df.sort_values(["active_months", "mrr_usd"], ascending=[False, False])
    df = df.drop_duplicates(subset=["account_id"], keep="first")

    # 3. Standardize text fields & impute missing values
    df["plan_name"] = df["plan_name"].astype(str).str.strip().str.title()
    df["onboarding_completed"] = (
        df["onboarding_completed"].astype(str).str.strip().str.lower().eq("yes").astype(int)
    )
    df["avg_weekly_logins"] = (
        pd.to_numeric(df["avg_weekly_logins"], errors="coerce")
        .fillna(df.groupby("plan_name")["avg_weekly_logins"].transform("median"))
        .astype(int)
    )
    df.loc[(df["is_churned"] == 1) & (df["cancel_reason"].isna()), "cancel_reason"] = "Unspecified"

    clean_path.parent.mkdir(parents=True, exist_ok=True)
    df.to_csv(clean_path, index=False)
    return df


def summarize_kpis(df: pd.DataFrame) -> None:
    total_accounts = len(df)
    churned = int(df["is_churned"].sum())
    active_mrr = df.loc[df["is_churned"] == 0, "mrr_usd"].sum()
    churned_mrr = df.loc[df["is_churned"] == 1, "mrr_usd"].sum()

    print(f"Total Accounts: {total_accounts:,} | Churned: {churned:,} ({churned/total_accounts:.1%})")
    print(f"Active MRR: ${active_mrr:,.0f} | Churned MRR: ${churned_mrr:,.0f}")
    print("\nChurn Rate by Onboarding Status:")
    print(df.groupby("onboarding_completed")["is_churned"].agg(["count", "mean"]))
    print("\nChurn Rate by Plan:")
    print(df.groupby("plan_name")["is_churned"].agg(["count", "mean"]))


if __name__ == "__main__":
    base = Path(__file__).resolve().parents[1]
    clean_df = clean_subscriptions(
        base / "data" / "raw" / "raw_saas_subscriptions.csv",
        base / "data" / "clean" / "clean_saas_subscriptions.csv",
    )
    summarize_kpis(clean_df)
