SE ChurnAnalysis;
GO

-- Q1: Average customer tenure before cancellation
-- (Only includes customers who actually churned - 
--  active customers are excluded to avoid right-censoring bias)
SELECT 
    AVG(days_as_customer) AS avg_tenure_days,
    AVG(days_as_customer) / 30.0 AS avg_tenure_months
FROM (
    SELECT 
        c.customer_id,
        DATEDIFF(DAY, c.signup_date, e.event_date) AS days_as_customer
    FROM customers c
    INNER JOIN subscription_events e 
        ON c.customer_id = e.customer_id AND e.event_type = 'cancel'
) AS churned_customers;

-- Result: ~138 days (~4.6 months) average tenure before churn


-- Q2: Average tenure by plan type
-- IMPORTANT: Uses c.initial_plan (the plan at signup), 
-- NOT e.plan_type (the plan at cancellation).
-- A customer who downgraded before cancelling would be 
-- misclassified under their new (lower) plan if we used 
-- the cancellation-time plan instead 
SELECT 
    initial_plan,
    AVG(days_as_customer) AS avg_days_as_customer
FROM (
    SELECT 
        c.customer_id,
        c.initial_plan,
        DATEDIFF(DAY, c.signup_date, e.event_date) AS days_as_customer
    FROM customers c
    INNER JOIN subscription_events e 
        ON c.customer_id = e.customer_id AND e.event_type = 'cancel'
) AS churned_customers
GROUP BY initial_plan;

-- Result: Basic = 119 days | Standard = 171 days | Premium = 183 days



-- Q3: Seasonality - does signup month affect churn speed?
-- Step 1: New signups per month (all customers, regardless of churn status)
SELECT 
    MONTH(signup_date) AS signup_month,
    COUNT(customer_id) AS new_customers
FROM customers
GROUP BY MONTH(signup_date)
ORDER BY signup_month;

-- Result: January (263) and September (205) have the highest signups,
-- roughly double most other months (~110-160)


-- Step 2: Average tenure of churned customers, by signup month
SELECT 
    MONTH(c.signup_date) AS signup_month,
    AVG(DATEDIFF(DAY, c.signup_date, e.event_date)) AS avg_tenure_days,
    COUNT(*) AS churned_count
FROM customers c
INNER JOIN subscription_events e 
    ON c.customer_id = e.customer_id AND e.event_type = 'cancel'
GROUP BY MONTH(c.signup_date)
ORDER BY signup_month;

-- Result: September signups churn faster than average (112 days vs ~130-174 
-- for most other months) despite being a high-signup month — this makes 
-- September a "trap" month: high acquisition volume but poor retention.
-- January, despite also being a high-signup month, does NOT show the same 
-- pattern (151 days, close to average) — the original hypothesis that 
-- January signups churn fast was NOT supported by the data.



-- Q4: Does downgrading precede full cancellation? (Window Function - LAG)

SELECT 
    COUNT(*) AS total_cancellations,
    SUM(CASE WHEN previous_event = 'downgrade' THEN 1 ELSE 0 END) AS cancellations_after_downgrade,
    (SUM(CASE WHEN previous_event = 'downgrade' THEN 1.0 ELSE 0.0 END) / COUNT(*)) * 100 AS pct_after_downgrade
FROM (
    SELECT 
        customer_id,
        event_type,
        LAG(event_type) OVER (PARTITION BY customer_id ORDER BY event_date) AS previous_event
    FROM subscription_events
) AS events_with_previous
WHERE event_type = 'cancel';

-- Result: 12.66% of cancellations were immediately preceded by a downgrade,
-- suggesting downgrade activity can serve as an early warning signal for churn risk.