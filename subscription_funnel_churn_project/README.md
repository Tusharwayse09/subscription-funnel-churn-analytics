# Subscription Product Funnel & Churn Analytics

## Project status
Starter project generated with **clearly labeled synthetic data** for portfolio practice. Do not present synthetic findings as real company results.

## Business question
Where do users drop out between signup, activation, and paid conversion, and which segments show possible retention risk?

## Tech stack
- MySQL 8+
- Python (Pandas, NumPy, Matplotlib)
- Power BI (dashboard built by importing the CSV files)
- Excel (optional initial profiling)

## Files and table grain
- `data/users.csv`: one row per user; signup date, cohort, channel, region, initial plan.
- `data/events.csv`: one row per event; a user can have multiple events.
- `data/subscriptions.csv`: one row per paid subscription; users without a paid conversion have no subscription row.
- `sql/analysis_queries.sql`: MySQL checks and analysis queries.
- `notebooks/analysis.py`: reproducible Python cleaning and analysis script.
- `reports/metric_dictionary.md`: metric definitions and denominators.
- `reports/decision_memo.md`: proposed experiment and guardrails.
- `power_bi/dashboard_build_guide.md`: recommended dashboard pages and relationships.

## Run the Python analysis
1. Install Python 3.10+.
2. Open a terminal in this project folder.
3. Install dependencies: `pip install pandas numpy matplotlib`.
4. Run: `python notebooks/analysis.py`.
5. See summary CSVs and PNG charts in `reports/`.

## Load to MySQL
1. Create a database named `subscription_analytics`.
2. Use MySQL Workbench's Table Data Import Wizard to import each CSV into tables named `users`, `events`, and `subscriptions`.
3. Ensure IDs are text, dates are DATE, and `monthly_price_usd` is numeric.
4. Run `sql/analysis_queries.sql` section by section.

## Power BI model
Recommended relationships:
- `users[user_id]` 1-to-many `events[user_id]`
- `users[user_id]` 1-to-many `subscriptions[user_id]`
Use single-direction filtering from users to facts. Avoid joining events directly to subscriptions into one flat table because multiple events can duplicate subscription rows.

Suggested pages:
1. Executive overview: signups, activation rate, signup-to-paid conversion, subscriptions, cancellation share.
2. Funnel: signup → activation → paid conversion.
3. Cohorts: signup cohort conversion trend and cohort-size table.
4. Segments: channel, region, initial plan.
5. Subscription status: cancellation share by plan and monthly cancellation counts.

## Limitations
- All records are synthetic and generated for demonstration.
- Signup channels are not accompanied by marketing costs, so ROI cannot be calculated.
- Cancellation share is not a time-adjusted churn rate.
- Event timing and conversion patterns are simulated, not observed.
- Segment differences are descriptive and do not prove causation.
- Late signup cohorts have shorter follow-up windows.

## Portfolio credibility checklist
- State table grain and metric denominators.
- Validate unique IDs and foreign keys.
- Do not claim statistical significance without an appropriate test and sample-size plan.
- Replace synthetic data with a documented public dataset before claiming real-world findings.
