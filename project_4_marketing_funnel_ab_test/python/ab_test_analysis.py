"""
Project 4: Marketing Funnel & Checkout A/B Test Statistical Analysis
Author: Data Analyst Portfolio
Purpose: Clean contaminated experiment logs, verify sample balance, and run two-proportion Z-tests.
"""

from math import erf, sqrt
from pathlib import Path
import pandas as pd


def two_proportion_z_test(ctrl_conv: int, ctrl_n: int, trt_conv: int, trt_n: int) -> dict:
    p1 = ctrl_conv / ctrl_n
    p2 = trt_conv / trt_n
    p_pool = (ctrl_conv + trt_conv) / (ctrl_n + trt_n)
    se_pool = sqrt(p_pool * (1 - p_pool) * (1 / ctrl_n + 1 / trt_n))
    z_stat = (p2 - p1) / se_pool
    # Two-sided p-value from standard normal CDF
    p_value = 2 * (1 - 0.5 * (1 + erf(abs(z_stat) / sqrt(2))))

    se_diff = sqrt((p1 * (1 - p1) / ctrl_n) + (p2 * (1 - p2) / trt_n))
    ci_low = (p2 - p1) - 1.96 * se_diff
    ci_high = (p2 - p1) + 1.96 * se_diff
    return {
        "ctrl_rate": p1,
        "trt_rate": p2,
        "abs_lift_pp": (p2 - p1) * 100,
        "rel_lift_pct": ((p2 - p1) / p1) * 100,
        "ci_95_pp": (ci_low * 100, ci_high * 100),
        "z_stat": z_stat,
        "p_value": p_value,
    }


def main() -> None:
    base = Path(__file__).resolve().parents[1]
    raw = pd.read_csv(base / "data" / "raw" / "raw_ab_test_sessions.csv")
    spend = pd.read_csv(base / "data" / "raw" / "channel_spend.csv")

    # 1. Drop bots & normalize group labels
    df = raw[raw["is_bot_flag"] == 0].copy()
    df["experiment_group"] = df["experiment_group"].astype(str).str.strip().str.title()

    # 2. Remove users exposed to BOTH Control and Treatment (experiment contamination)
    group_counts = df.groupby("user_id")["experiment_group"].nunique()
    contaminated_ids = group_counts[group_counts > 1].index
    df = df[~df["user_id"].isin(contaminated_ids)].drop_duplicates(subset=["session_id"])

    df.drop(columns=["is_bot_flag"]).to_csv(
        base / "data" / "clean" / "clean_ab_test_sessions.csv", index=False
    )

    for label, subset in [("Overall", df), ("Mobile", df[df["device_type"] == "Mobile"]), ("Desktop", df[df["device_type"] == "Desktop"])]:
        c = subset[subset["experiment_group"] == "Control"]
        t = subset[subset["experiment_group"] == "Treatment"]
        res = two_proportion_z_test(int(c["completed_purchase"].sum()), len(c), int(t["completed_purchase"].sum()), len(t))
        print(
            f"{label}: Ctrl={res['ctrl_rate']:.2%}, Trt={res['trt_rate']:.2%}, "
            f"Lift={res['abs_lift_pp']:+.2f}pp (z={res['z_stat']:.2f}, p={res['p_value']:.2e})"
        )

    channel_perf = (
        df.groupby("utm_source", as_index=False)
        .agg(sessions=("session_id", "count"), purchases=("completed_purchase", "sum"), revenue=("order_value_usd", "sum"))
        .merge(spend, on="utm_source", how="left")
    )
    channel_perf["roas"] = channel_perf["revenue"] / channel_perf["ad_spend_usd"]
    channel_perf["cac"] = channel_perf["ad_spend_usd"] / channel_perf["purchases"]
    print("\nChannel ROAS & CAC:")
    print(channel_perf.sort_values("roas", ascending=False).to_string(index=False))


if __name__ == "__main__":
    main()
