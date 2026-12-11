# Decision Memo — Subscription Funnel & Churn

## Decision question
Where should the product team investigate funnel leakage, and what experiment could improve activation without harming user experience?

## What this project measures
This demonstration uses synthetic users, signup events, activation events, paid-conversion events, and subscription status. It measures signup-to-activation and signup-to-paid conversion by cohort, signup channel, region, and initial plan.

## Proposed next step
Run a controlled onboarding experiment for newly signed-up users who have not activated within 24 hours:
- **Treatment:** a short, in-product checklist highlighting one core action, plus one reminder.
- **Control:** current onboarding experience.
- **Mechanism:** reduce uncertainty and time-to-first-value, making activation easier.
- **Primary success metric:** activation within 7 days of signup.
- **Secondary metric:** signup-to-paid conversion within 30 days.
- **Guardrails:** unsubscribe/notification opt-out rate, support contacts per user, and 7-day retention.
- **Randomization unit:** user, assigned at signup; keep assignment stable across devices if possible.
- **Analysis:** intention-to-treat difference in activation rate with confidence intervals; predefine sample size and test duration before launch.

## Important caution
This memo is a proposal, not a claim that the experiment will work. Synthetic data can validate the workflow but cannot justify a real product decision. Before rollout, use production event data, verify instrumentation, check sample sizes, and assess segment balance. Observational differences are not causal evidence.
