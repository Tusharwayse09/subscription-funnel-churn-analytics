# Power BI Dashboard Build Guide

## Import
Get Data → Text/CSV → import `data/users.csv`, `data/events.csv`, and `data/subscriptions.csv`.

## Model
- `users[user_id]` (one) → `events[user_id]` (many)
- `users[user_id]` (one) → `subscriptions[user_id]` (many)
- Use single-direction relationships from users to fact tables.
- Keep the events table separate; don't merge raw events and subscriptions into one table.

## Suggested measures (DAX)
```DAX
Signups = DISTINCTCOUNT(users[user_id])

Activated Users =
CALCULATE(
    DISTINCTCOUNT(events[user_id]),
    events[event_name] = "activation"
)

Paid Conversion Users =
CALCULATE(
    DISTINCTCOUNT(events[user_id]),
    events[event_name] = "paid_conversion"
)

Activation Rate =
DIVIDE([Activated Users], [Signups], 0)

Signup to Paid Conversion =
DIVIDE([Paid Conversion Users], [Signups], 0)

Subscriptions =
DISTINCTCOUNT(subscriptions[subscription_id])

Cancelled Subscriptions =
CALCULATE(
    DISTINCTCOUNT(subscriptions[subscription_id]),
    subscriptions[subscription_status] = "cancelled"
)

Cancellation Share =
DIVIDE([Cancelled Subscriptions], [Subscriptions], 0)
```
Format rate measures as percentages. The cancellation measure is a cancellation share, not time-adjusted churn.

## Page 1 — Overview
Cards: Signups, Activated Users, Activation Rate, Paid Conversion Users, Signup-to-Paid Conversion, Subscriptions, Cancellation Share.
Charts: monthly signup trend; funnel by step; cancellation share by plan.
Slicers: signup cohort, channel, region, initial plan.

## Page 2 — Funnel
Funnel visual with Signup, Activation, Paid Conversion. Add clustered bars for activation and paid conversion by channel. Keep the denominator definitions visible.

## Page 3 — Cohorts
Line chart: signup cohort on X-axis, signup-to-paid conversion on Y-axis. Add a table with cohort size to make small denominators visible. Late cohorts have less observation time.

## Page 4 — Segment & cancellation
Bar charts for conversion by region and initial plan; cancellation share by plan; monthly cancellation counts. Show sample sizes in tooltips.

## Design
Use clear titles, consistent number formatting, readable labels, and neutral colors. Add a visible note: "Synthetic demonstration data — not real company performance."
