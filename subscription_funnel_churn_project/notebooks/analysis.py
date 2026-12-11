from pathlib import Path
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
OUT = ROOT / "reports"
OUT.mkdir(exist_ok=True)

users = pd.read_csv(DATA / "users.csv", parse_dates=["signup_date"])
events = pd.read_csv(DATA / "events.csv", parse_dates=["event_date"])
subs = pd.read_csv(DATA / "subscriptions.csv", parse_dates=["subscription_start_date", "cancellation_date"])

# Quality checks
assert users["user_id"].is_unique, "Duplicate user_id in users"
assert events["event_id"].is_unique, "Duplicate event_id in events"
assert set(events["user_id"]).issubset(set(users["user_id"])), "Events contain unknown users"
assert set(subs["user_id"]).issubset(set(users["user_id"])), "Subscriptions contain unknown users"

# User-level flags: one row per user prevents event-level row multiplication
flags = events.pivot_table(index="user_id", columns="event_name", values="event_id",
                           aggfunc="count", fill_value=0)
for col in ["activation", "paid_conversion", "signup"]:
    if col not in flags:
        flags[col] = 0
flags = flags[["signup", "activation", "paid_conversion"]].gt(0).astype(int).reset_index()
analysis = users.merge(flags, on="user_id", how="left").fillna(0)

# Funnel metrics with explicit denominators
funnel = pd.DataFrame([
    {"step": "Signup", "users": analysis["user_id"].nunique(), "denominator": analysis["user_id"].nunique()},
    {"step": "Activation", "users": int(analysis["activation"].sum()), "denominator": analysis["user_id"].nunique()},
    {"step": "Paid conversion", "users": int(analysis["paid_conversion"].sum()), "denominator": analysis["user_id"].nunique()},
])
funnel["rate_pct"] = 100 * funnel["users"] / funnel["denominator"]
funnel.to_csv(OUT / "funnel_summary.csv", index=False)

by_channel = analysis.groupby("signup_channel", as_index=False).agg(
    signups=("user_id", "nunique"),
    activated_users=("activation", "sum"),
    paid_users=("paid_conversion", "sum")
)
by_channel["activation_rate_pct"] = 100 * by_channel["activated_users"] / by_channel["signups"]
by_channel["signup_to_paid_pct"] = 100 * by_channel["paid_users"] / by_channel["signups"]
by_channel.to_csv(OUT / "funnel_by_channel.csv", index=False)

cohorts = analysis.groupby("signup_cohort", as_index=False).agg(
    signups=("user_id", "nunique"),
    activated_users=("activation", "sum"),
    paid_users=("paid_conversion", "sum")
)
cohorts["activation_rate_pct"] = 100 * cohorts["activated_users"] / cohorts["signups"]
cohorts["signup_to_paid_pct"] = 100 * cohorts["paid_users"] / cohorts["signups"]
cohorts.to_csv(OUT / "funnel_by_cohort.csv", index=False)

# Subscription cancellation share is NOT a true time-adjusted churn rate.
churn = subs.groupby("plan", as_index=False).agg(
    subscriptions=("subscription_id", "nunique"),
    cancelled=("subscription_status", lambda s: (s == "cancelled").sum()),
    monthly_price_usd=("monthly_price_usd", "mean")
)
churn["cancellation_share_pct"] = 100 * churn["cancelled"] / churn["subscriptions"]
churn.to_csv(OUT / "cancellation_by_plan.csv", index=False)

plt.figure()
plt.plot(cohorts["signup_cohort"], cohorts["signup_to_paid_pct"], marker="o")
plt.xticks(rotation=60, ha="right")
plt.ylabel("Signup-to-paid conversion (%)")
plt.title("Signup cohort conversion trend")
plt.tight_layout()
plt.savefig(OUT / "cohort_conversion_trend.png", dpi=160)
plt.close()

plt.figure()
plt.bar(by_channel["signup_channel"], by_channel["signup_to_paid_pct"])
plt.ylabel("Signup-to-paid conversion (%)")
plt.title("Signup-to-paid conversion by channel")
plt.xticks(rotation=25, ha="right")
plt.tight_layout()
plt.savefig(OUT / "conversion_by_channel.png", dpi=160)
plt.close()

print("Analysis complete. See reports/ for summary CSVs and charts.")
print(f"Users: {users['user_id'].nunique():,}; events: {events['event_id'].nunique():,}; subscriptions: {subs['subscription_id'].nunique():,}")
print("Reminder: this is synthetic demonstration data; findings are not real-company evidence.")
