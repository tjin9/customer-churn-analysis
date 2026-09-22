# Customer Churn & Cohort Analysis (SQL)

SQL-based analysis of subscription customer behavior, identifying churn patterns,
plan-tier retention differences, seasonal risk periods, and early warning signals
for customer cancellation — built for a subscription-based business.

## Business Context

Acting as a Data Analyst, this project answers key retention questions a Product
Manager would ask to understand why customers are leaving and how to intervene earlier.

## Dataset

**Note: This dataset is synthetically generated**, not sourced from a real company.
It was built to realistically simulate subscription behavior (seasonal signup patterns,
plan-tier retention differences, and downgrade-before-cancel behavior) in order to
practice relational database design and SQL analysis — including joins, CTEs, and
window functions — on a multi-table schema.

- **customers**: 1,800 customers with signup date, initial plan, and country
- **subscription_events**: 2,592 events (signups, plan downgrades, and cancellations)

Setup script: [`sql/setup_database.sql`](sql/setup_database.sql) (SQL Server / T-SQL)

## Business Questions & Key Findings

### 1. What is the average customer tenure before cancellation?
Customers who cancelled stayed for an average of **138 days (~4.6 months)** before
churning. This excludes still-active customers to avoid biasing the average with
incomplete lifespans (right-censoring).

### 2. Does plan type affect customer retention?
Yes — retention increases clearly with plan tier: **Basic customers churn fastest
(119 days avg)**, followed by **Standard (171 days)**, and **Premium retains
customers longest (183 days)**. This confirms higher-tier subscribers are more loyal,
supporting investment in upgrade incentives.

### 3. Is there a seasonal pattern in signups and churn speed?
**January and September have the highest signup volume** (263 and 205 new customers,
roughly double other months). However, **September signups churn notably faster
than average (112 days vs. ~130-174 for most months)**, making it a high-volume but
low-retention "trap" month — worth flagging for targeted onboarding or retention
campaigns. January, despite similar signup volume, does not show the same fast-churn
pattern (151 days, close to average).

### 4. Does downgrading to a cheaper plan precede full cancellation?
**12.66% of all cancellations (89 out of 703)** were immediately preceded by a
plan downgrade. This suggests downgrade activity can serve as an **early warning
signal** — customers who recently downgraded could be proactively targeted with
retention offers before they cancel entirely.

## Technical Highlights

- Designed a two-table relational schema (`customers`, `subscription_events`) to
  reflect how subscription data is typically structured in production systems
- Used `LEFT JOIN` to correctly distinguish still-active customers (no cancellation
  event) from churned customers, avoiding survivorship bias
- Applied `DATEDIFF` and `GROUP BY` to compute and compare tenure across segments
- Used `initial_plan` (signup-time plan) rather than the plan at cancellation to
  classify customers by tier — using the latter was tested and found to distort
  results, since downgraded customers would be misclassified under their new plan
- Used the `LAG()` window function with `PARTITION BY` and `ORDER BY` to identify
  each customer's prior event, enabling sequence-based analysis (detecting
  downgrade-before-cancel patterns) that a simple `GROUP BY` cannot express

## Tools
- Microsoft SQL Server / T-SQL
- SQL Server Management Studio (SSMS)

## How to Run
1. Open [`sql/setup_database.sql`](sql/setup_database.sql) in SSMS and execute it
   (creates the `ChurnAnalysis` database and populates both tables)
2. Open [`sql/churn_analysis.sql`](sql/churn_analysis.sql) to run the analysis queries

## Project Structure
```
├── sql/
│   ├── setup_database.sql   # Database + table creation, sample data
│   └── churn_analysis.sql   # All analysis queries with comments
├── images/                  # Query result screenshots (optional)
└── README.md
```
## Author

**Tasneem** — Computer Science student, self-studying Data Science & AI.
[GitHub: tjin9](https://github.com/tjin9)

