# Metric Dictionary

| Metric | Definition | Numerator | Denominator / grain | Caveat |
|---|---|---|---|---|
| Signups | Unique users by signup cohort | Unique user_id | All users in selected cohort | One row per user in users table |
| Activation rate | Share of signups with an activation event | Unique users with >=1 activation event | Unique signups | Activation means event_name = activation |
| Signup-to-paid conversion | Share of signups with a paid_conversion event | Unique users with >=1 paid_conversion event | Unique signups | Event-based conversion flag; synthetic data |
| Channel conversion | Signup-to-paid conversion by signup_channel | Paid users in channel | Signups in channel | Descriptive; not marketing ROI |
| Cancellation share | Subscriptions marked cancelled in the extract | Cancelled subscription rows | All subscription rows for plan | Not time-adjusted churn; exposure duration differs |
| Monthly cancellations | Cancellation records by cancellation month | Cancelled subscriptions with date in month | Count, not a rate | No eligible-customer denominator supplied |
| Cohort | Signup month | N/A | Users grouped by signup month | Late cohorts have less observation time |
| Plan comparison | Funnel/cancellation metrics by plan | Metric-specific | Users or subscriptions as specified | Selection effects/confounders may explain differences |

## Important definitions
- **Activation:** at least one `activation` event within the generated event records. Events are synthetic and may occur up to 7 days after signup.
- **Paid conversion:** at least one `paid_conversion` event. The subscriptions table includes only users who converted.
- **Churn limitation:** cancellation share is not a proper survival-adjusted churn rate because users have different follow-up windows and the dataset is a fixed extract.
- **Causal limitation:** observed differences do not prove that channel, plan, or activation caused conversion or cancellation.
