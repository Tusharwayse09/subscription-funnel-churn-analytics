-- Subscription Product Funnel & Churn Analytics
-- Dialect: MySQL 8+
-- Data is synthetic. See README.md for grain and limitations.

CREATE DATABASE IF NOT EXISTS subscription_analytics;
USE subscription_analytics;

-- Import data/users.csv, data/events.csv, data/subscriptions.csv into tables
-- named users, events, subscriptions using MySQL Workbench Table Data Import Wizard.

-- 1. Basic row counts and duplicate checks
SELECT COUNT(*) AS user_rows, COUNT(DISTINCT user_id) AS unique_users FROM users;
SELECT COUNT(*) AS event_rows, COUNT(DISTINCT event_id) AS unique_events FROM events;
SELECT COUNT(*) AS subscription_rows,
       COUNT(DISTINCT subscription_id) AS unique_subscriptions,
       COUNT(DISTINCT user_id) AS subscribed_users
FROM subscriptions;

-- 2. Funnel by signup cohort. Denominator at each step = all users who signed up
WITH user_steps AS (
  SELECT u.user_id, u.signup_cohort, u.signup_channel, u.region,
         MAX(e.event_name = 'activation') AS activated,
         MAX(e.event_name = 'paid_conversion') AS paid
  FROM users u
  LEFT JOIN events e ON u.user_id = e.user_id
  GROUP BY u.user_id, u.signup_cohort, u.signup_channel, u.region
)
SELECT signup_cohort,
       COUNT(*) AS signups,
       SUM(activated) AS activated_users,
       ROUND(100.0 * SUM(activated) / NULLIF(COUNT(*),0), 2) AS activation_rate_pct,
       SUM(paid) AS paid_users,
       ROUND(100.0 * SUM(paid) / NULLIF(COUNT(*),0), 2) AS signup_to_paid_pct
FROM user_steps
GROUP BY signup_cohort
ORDER BY signup_cohort;

-- 3. Funnel by signup channel
WITH user_steps AS (
  SELECT u.user_id, u.signup_channel,
         MAX(e.event_name = 'activation') AS activated,
         MAX(e.event_name = 'paid_conversion') AS paid
  FROM users u LEFT JOIN events e ON u.user_id = e.user_id
  GROUP BY u.user_id, u.signup_channel
)
SELECT signup_channel, COUNT(*) AS signups,
       SUM(activated) AS activated_users,
       ROUND(100.0 * SUM(activated) / COUNT(*), 2) AS activation_rate_pct,
       SUM(paid) AS paid_users,
       ROUND(100.0 * SUM(paid) / COUNT(*), 2) AS signup_to_paid_pct
FROM user_steps
GROUP BY signup_channel
ORDER BY signup_to_paid_pct DESC;

-- 4. Paid conversion by region and initial plan
WITH user_steps AS (
  SELECT u.user_id, u.region, u.initial_plan,
         MAX(e.event_name = 'paid_conversion') AS paid
  FROM users u LEFT JOIN events e ON u.user_id = e.user_id
  GROUP BY u.user_id, u.region, u.initial_plan
)
SELECT region, initial_plan, COUNT(*) AS signups, SUM(paid) AS paid_users,
       ROUND(100.0 * SUM(paid) / COUNT(*), 2) AS signup_to_paid_pct
FROM user_steps
GROUP BY region, initial_plan
HAVING COUNT(*) >= 20
ORDER BY signup_to_paid_pct DESC;

-- 5. Cancellation summary by plan
SELECT plan, COUNT(*) AS subscriptions,
       SUM(subscription_status = 'cancelled') AS cancelled_subscriptions,
       ROUND(100.0 * SUM(subscription_status = 'cancelled') / COUNT(*), 2) AS cancellation_share_pct,
       AVG(monthly_price_usd) AS avg_monthly_price_usd
FROM subscriptions
GROUP BY plan
ORDER BY cancellation_share_pct DESC;

-- 6. Monthly cancellation counts (cancellations observed in dataset window)
SELECT DATE_FORMAT(cancellation_date, '%Y-%m') AS cancellation_month,
       COUNT(*) AS cancellations
FROM subscriptions
WHERE cancellation_date IS NOT NULL
GROUP BY DATE_FORMAT(cancellation_date, '%Y-%m')
ORDER BY cancellation_month;

-- 7. Activation versus paid conversion (descriptive, not causal)
WITH steps AS (
  SELECT u.user_id,
         MAX(e.event_name = 'activation') AS activated,
         MAX(e.event_name = 'paid_conversion') AS paid
  FROM users u LEFT JOIN events e ON u.user_id = e.user_id
  GROUP BY u.user_id
)
SELECT activated, COUNT(*) AS users,
       SUM(paid) AS paid_users,
       ROUND(100.0 * SUM(paid) / COUNT(*), 2) AS paid_conversion_pct
FROM steps
GROUP BY activated;
