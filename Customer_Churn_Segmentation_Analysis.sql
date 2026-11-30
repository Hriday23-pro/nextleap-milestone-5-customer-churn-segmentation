-- Customer Churn and Segmentation Analysis
-- Database: PostgreSQL
-- Table: public.churn_customers
-- Queries are in the order used for the analysis. Parts A to G follow the structure of the starter queries,
-- with extra profile, complaint and satisfaction checks added.

-- 1. Create a table for the customer churn data.
CREATE TABLE churn_customers (
    customer_id TEXT,
    age INTEGER,
    gender TEXT,
    marital_status TEXT,
    education_level TEXT,
    employment_status TEXT,
    income NUMERIC,
    city TEXT,
    credit_score INTEGER,
    account_age_months INTEGER,
    card_type TEXT,
    credit_limit NUMERIC,
    annual_fee NUMERIC,
    interest_rate NUMERIC,
    num_products INTEGER,
    has_loan INTEGER,
    has_savings_account INTEGER,
    monthly_spending NUMERIC,
    avg_transaction_amount NUMERIC,
    monthly_transactions NUMERIC,
    online_transactions NUMERIC,
    international_transactions NUMERIC,
    cash_withdrawals NUMERIC,
    utilization_ratio NUMERIC,
    payment_delay_count INTEGER,
    late_payment_amount NUMERIC,
    app_logins_monthly NUMERIC,
    website_visits_monthly NUMERIC,
    customer_service_calls INTEGER,
    complaints_count INTEGER,
    support_satisfaction NUMERIC,
    reward_points NUMERIC,
    offers_received INTEGER,
    offers_redeemed INTEGER,
    financial_stress_score NUMERIC,
    engagement_score NUMERIC,
    customer_value_score NUMERIC,
    churn_risk_score NUMERIC,
    churn_probability NUMERIC,
    churned INTEGER
);

-- Import the CSV into churn_customers using pgAdmin's Import/Export window.

-- ======================================================================
-- PART A: DATA CHECKS
-- ======================================================================

-- 2. Check that every row is a unique customer (total rows vs distinct customer IDs).
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT customer_id) AS unique_customers
FROM churn_customers;

-- 3. Check the number of customers, churned customers, and retained customers.
SELECT COUNT(*) AS total_customers,
       SUM(churned) AS churned_customers,
       COUNT(*) - SUM(churned) AS retained_customers
FROM churn_customers;

-- 4. Calculate the overall churn rate (the baseline) and the high- and low-churn cutoffs.
SELECT COUNT(*) AS total_customers,
       SUM(churned) AS churned_customers,
       ROUND(100.0 * SUM(churned) / COUNT(*), 3) AS portfolio_churn_pct,
       ROUND(100.0 * SUM(churned) / COUNT(*) * 1.5, 3) AS high_churn_cutoff_pct,
       ROUND(100.0 * SUM(churned) / COUNT(*) * 0.6, 3) AS low_churn_cutoff_pct
FROM churn_customers;

-- ======================================================================
-- PART B: SINGLE-FIELD RESULTS - BEHAVIOUR
-- ======================================================================

-- 5. Compare churn for each payment-delay count (0, 1, 2, 3, 4, 5+).
WITH bands AS (
    SELECT CASE WHEN payment_delay_count >= 5 THEN '5+'
                ELSE payment_delay_count::text END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name AS payment_delays, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN '5+' THEN 99 ELSE group_name::int END;

-- 6. Compare churn for each service-call count (0, 1, 2, 3, 4, 5+).
WITH bands AS (
    SELECT CASE WHEN customer_service_calls >= 5 THEN '5+'
                ELSE customer_service_calls::text END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name AS service_calls, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN '5+' THEN 99 ELSE group_name::int END;

-- 7. Compare churn by number of products held.
WITH counts AS (
    SELECT num_products AS group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM churn_customers GROUP BY num_products
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts ORDER BY group_name;

-- 8. Check the engagement-score range and quartiles before setting bands.
SELECT MIN(engagement_score) AS minimum_score,
       ROUND((PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY engagement_score))::numeric, 2) AS lower_quartile,
       ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY engagement_score))::numeric, 2) AS middle_value,
       ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY engagement_score))::numeric, 2) AS upper_quartile,
       MAX(engagement_score) AS maximum_score
FROM churn_customers;

-- 9. Compare churn across engagement-score bands (80 or more is the high-engagement group).
WITH bands AS (
    SELECT CASE WHEN engagement_score < 20 THEN 'Below 20'
                WHEN engagement_score < 40 THEN '20 to under 40'
                WHEN engagement_score < 60 THEN '40 to under 60'
                WHEN engagement_score < 80 THEN '60 to under 80'
                ELSE '80 or more' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name AS engagement_band, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Below 20' THEN 1 WHEN '20 to under 40' THEN 2 WHEN '40 to under 60' THEN 3
                         WHEN '60 to under 80' THEN 4 ELSE 5 END;

-- 10. Check the utilisation range and quartiles before setting bands.
SELECT MIN(utilization_ratio) AS minimum_utilisation,
       ROUND((PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY utilization_ratio))::numeric, 3) AS lower_quartile,
       ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY utilization_ratio))::numeric, 3) AS middle_value,
       ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY utilization_ratio))::numeric, 3) AS upper_quartile,
       MAX(utilization_ratio) AS maximum_utilisation
FROM churn_customers;

-- 11. Compare churn across utilisation quartiles.
WITH bands AS (
    SELECT CASE WHEN utilization_ratio < 0.250 THEN 'Below 25%'
                WHEN utilization_ratio < 0.361 THEN '25% to under 36.1%'
                WHEN utilization_ratio < 0.491 THEN '36.1% to under 49.1%'
                ELSE '49.1% or more' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Below 25%' THEN 1 WHEN '25% to under 36.1%' THEN 2 WHEN '36.1% to under 49.1%' THEN 3 ELSE 4 END;

-- 12. Compare churn above and below 50% utilisation (the cutoff used in the high-priority group).
WITH bands AS (
    SELECT CASE WHEN utilization_ratio >= 0.5 THEN '50% or more' ELSE 'Below 50%' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name AS utilisation_band, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts ORDER BY group_name DESC;

-- 13. Compare churn by complaint count, keeping the small counts clear.
WITH bands AS (
    SELECT CASE WHEN complaints_count = 0 THEN '0 complaints'
                WHEN complaints_count = 1 THEN '1 complaint'
                WHEN complaints_count = 2 THEN '2 complaints'
                ELSE '3+ complaints' END AS complaint_band,
           churned
    FROM churn_customers
), counts AS (
    SELECT complaint_band, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY complaint_band
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT complaint_band, customers, churned_customers,
       ROUND(100.0 * customers / total_customers, 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct
FROM counts CROSS JOIN totals
ORDER BY CASE complaint_band WHEN '0 complaints' THEN 1 WHEN '1 complaint' THEN 2 WHEN '2 complaints' THEN 3 ELSE 4 END;

-- 14. Compare churn across support-satisfaction bands.
WITH bands AS (
    SELECT CASE WHEN support_satisfaction < 2 THEN 'Below 2'
                WHEN support_satisfaction < 3 THEN '2 to under 3'
                WHEN support_satisfaction < 4 THEN '3 to under 4'
                ELSE '4 or more' END AS satisfaction_band,
           churned
    FROM churn_customers
), counts AS (
    SELECT satisfaction_band, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY satisfaction_band
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT satisfaction_band, customers, churned_customers,
       ROUND(100.0 * customers / total_customers, 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct
FROM counts CROSS JOIN totals
ORDER BY CASE satisfaction_band WHEN 'Below 2' THEN 1 WHEN '2 to under 3' THEN 2 WHEN '3 to under 4' THEN 3 ELSE 4 END;

-- ======================================================================
-- PART C: SINGLE-FIELD RESULTS - PROFILE
-- ======================================================================

-- 15. Compare churn across age bands: under 30, 30-39, 40-49, 50-59, and 60+.
WITH bands AS (
    SELECT CASE WHEN age < 30 THEN 'Under 30'
                WHEN age < 40 THEN '30-39'
                WHEN age < 50 THEN '40-49'
                WHEN age < 60 THEN '50-59'
                ELSE '60+' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Under 30' THEN 1 WHEN '30-39' THEN 2 WHEN '40-49' THEN 3 WHEN '50-59' THEN 4 ELSE 5 END;

-- 16. Compare churn across account-tenure bands.
WITH bands AS (
    SELECT CASE WHEN account_age_months < 12 THEN 'Under 1 year'
                WHEN account_age_months < 36 THEN '1 to under 3 years'
                WHEN account_age_months < 60 THEN '3 to under 5 years'
                WHEN account_age_months < 120 THEN '5 to under 10 years'
                ELSE '10+ years' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Under 1 year' THEN 1 WHEN '1 to under 3 years' THEN 2 WHEN '3 to under 5 years' THEN 3 WHEN '5 to under 10 years' THEN 4 ELSE 5 END;

-- 17. Check the credit-limit range and quartiles before setting bands.
SELECT MIN(credit_limit) AS minimum_limit,
       ROUND((PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY credit_limit))::numeric, 2) AS lower_quartile,
       ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY credit_limit))::numeric, 2) AS middle_value,
       ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY credit_limit))::numeric, 2) AS upper_quartile,
       MAX(credit_limit) AS maximum_limit
FROM churn_customers;

-- 18. Compare churn across credit-limit quartiles.
WITH bands AS (
    SELECT CASE WHEN credit_limit < 7700 THEN 'Below 7,700'
                WHEN credit_limit < 13400 THEN '7,700 to under 13,400'
                WHEN credit_limit < 23100 THEN '13,400 to under 23,100'
                ELSE '23,100 or more' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Below 7,700' THEN 1 WHEN '7,700 to under 13,400' THEN 2 WHEN '13,400 to under 23,100' THEN 3 ELSE 4 END;

-- 19. Check income range and quartiles before setting income bands.
SELECT MIN(income) AS minimum_income,
       ROUND((PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY income))::numeric, 2) AS lower_quartile,
       ROUND((PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY income))::numeric, 2) AS median_income,
       ROUND((PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY income))::numeric, 2) AS upper_quartile,
       MAX(income) AS maximum_income
FROM churn_customers;

-- 20. Compare churn across income quartiles.
WITH bands AS (
    SELECT CASE WHEN income < 44670.95 THEN 'Lower income'
                WHEN income < 67196.33 THEN 'Lower-middle income'
                WHEN income < 101188.72 THEN 'Upper-middle income'
                ELSE 'Higher income' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts
ORDER BY CASE group_name WHEN 'Lower income' THEN 1 WHEN 'Lower-middle income' THEN 2 WHEN 'Upper-middle income' THEN 3 ELSE 4 END;

-- 21. Compare churn by card type.
WITH counts AS (
    SELECT card_type AS group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM churn_customers GROUP BY card_type
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts ORDER BY group_name;

-- 22. Compare churn for customers with and without an annual fee.
WITH bands AS (
    SELECT CASE WHEN annual_fee > 0 THEN 'Annual fee charged' ELSE 'No annual fee' END AS group_name,
           churned
    FROM churn_customers
), counts AS (
    SELECT group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY group_name
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts ORDER BY group_name;

-- 23. Check churn by education, employment, gender, and marital status.
WITH attribute_groups AS (
    SELECT 'Education level' AS attribute, education_level AS group_name, churned FROM churn_customers
    UNION ALL SELECT 'Employment status', employment_status, churned FROM churn_customers
    UNION ALL SELECT 'Gender', gender, churned FROM churn_customers
    UNION ALL SELECT 'Marital status', marital_status, churned FROM churn_customers
), counts AS (
    SELECT attribute, group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM attribute_groups GROUP BY attribute, group_name
)
SELECT attribute, group_name, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (PARTITION BY attribute), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (PARTITION BY attribute), 2) AS share_of_all_churn_pct
FROM counts ORDER BY attribute, group_name;

-- ======================================================================
-- PART D: KEY SEGMENTS
-- ======================================================================

-- 24. Compare the four key segments: 2+ payment delays, 5+ service calls, 3+ products, engagement 80+.
WITH segment_rows AS (
    SELECT 1 AS sort_no, 'Payment delays >= 2' AS group_name, churned FROM churn_customers WHERE payment_delay_count >= 2
    UNION ALL SELECT 2, 'Service calls >= 5', churned FROM churn_customers WHERE customer_service_calls >= 5
    UNION ALL SELECT 3, 'Products >= 3', churned FROM churn_customers WHERE num_products >= 3
    UNION ALL SELECT 4, 'Engagement score >= 80', churned FROM churn_customers WHERE engagement_score >= 80
), counts AS (
    SELECT sort_no, group_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM segment_rows GROUP BY sort_no, group_name
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT group_name, customers, churned_customers,
       ROUND(100.0 * customers / total_customers, 2) AS share_of_total_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct
FROM counts CROSS JOIN totals
ORDER BY sort_no;

-- 25. List all high- and low-churn segments that meet the 5% size rule (5,000+ customers).
WITH segment_rows AS (
    SELECT 'High: 2+ payment delays' AS segment_name, churned FROM churn_customers WHERE payment_delay_count >= 2
    UNION ALL SELECT 'High: 4+ service calls', churned FROM churn_customers WHERE customer_service_calls >= 4
    UNION ALL SELECT 'Low: 3 products', churned FROM churn_customers WHERE num_products = 3
    UNION ALL SELECT 'High: 0-1 delays and 4+ calls', churned FROM churn_customers WHERE payment_delay_count <= 1 AND customer_service_calls >= 4
    UNION ALL SELECT 'High: 2+ delays and 0-1 calls', churned FROM churn_customers WHERE payment_delay_count >= 2 AND customer_service_calls <= 1
    UNION ALL SELECT 'Low: 3+ products and 0 delays', churned FROM churn_customers WHERE num_products >= 3 AND payment_delay_count = 0
    UNION ALL SELECT 'High: 1 product and 1+ delays', churned FROM churn_customers WHERE num_products = 1 AND payment_delay_count >= 1
    UNION ALL SELECT 'High: satisfaction below 2', churned FROM churn_customers WHERE support_satisfaction < 2
    UNION ALL SELECT 'High: 3+ complaints', churned FROM churn_customers WHERE complaints_count >= 3
    UNION ALL SELECT 'High: 2 complaints', churned FROM churn_customers WHERE complaints_count = 2
    UNION ALL SELECT 'High: satisfaction 2 to under 3', churned FROM churn_customers WHERE support_satisfaction >= 2 AND support_satisfaction < 3
    UNION ALL SELECT 'Low: satisfaction 4 or more', churned FROM churn_customers WHERE support_satisfaction >= 4
    UNION ALL SELECT 'Low: 2 products and 0 delays', churned FROM churn_customers WHERE num_products = 2 AND payment_delay_count = 0
    UNION ALL SELECT 'High: 5+ service calls', churned FROM churn_customers WHERE customer_service_calls >= 5
    UNION ALL SELECT 'Low: 3+ products', churned FROM churn_customers WHERE num_products >= 3
    UNION ALL SELECT 'Low: engagement 80+', churned FROM churn_customers WHERE engagement_score >= 80
    UNION ALL SELECT 'Low: 3+ products, engagement 80+, 0 delays', churned FROM churn_customers WHERE num_products >= 3 AND engagement_score >= 80 AND payment_delay_count = 0
), counts AS (
    SELECT segment_name, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM segment_rows GROUP BY segment_name
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn
    FROM churn_customers
)
SELECT segment_name, customers, churned_customers,
       ROUND(100.0 * customers / total_customers, 2) AS share_of_total_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct,
       CASE WHEN 100.0 * churned_customers / customers >= 100.0 * total_churn / total_customers * 1.5 THEN 'High'
            WHEN 100.0 * churned_customers / customers <= 100.0 * total_churn / total_customers * 0.6 THEN 'Low'
            ELSE 'Average' END AS churn_class
FROM counts CROSS JOIN totals
WHERE customers >= total_customers * 0.05
  AND (100.0 * churned_customers / customers >= 100.0 * total_churn / total_customers * 1.5
       OR 100.0 * churned_customers / customers <= 100.0 * total_churn / total_customers * 0.6)
ORDER BY churn_class, segment_name;

-- ======================================================================
-- PART E: COMBINED GROUPS
-- ======================================================================

-- 26. High-priority group: 2+ payment delays and utilisation of 50% or more.
SELECT 'Payment delays >= 2 and utilisation >= 50%' AS group_name,
       COUNT(*) AS customers,
       SUM(churned) AS churned_customers,
       ROUND(100.0 * SUM(churned) / COUNT(*), 2) AS churn_rate_pct,
       ROUND(100.0 * SUM(churned) / (SELECT SUM(churned) FROM churn_customers), 2) AS share_of_all_churn_pct
FROM churn_customers
WHERE payment_delay_count >= 2
  AND utilization_ratio >= 0.5;

-- 27. Very stable group: 3+ products, engagement score of 80 or more, and no payment delays.
SELECT 'Products >= 3, engagement >= 80, 0 payment delays' AS group_name,
       COUNT(*) AS customers,
       SUM(churned) AS churned_customers,
       ROUND(100.0 * SUM(churned) / COUNT(*), 2) AS churn_rate_pct,
       ROUND(100.0 * SUM(churned) / (SELECT SUM(churned) FROM churn_customers), 2) AS share_of_all_churn_pct
FROM churn_customers
WHERE num_products >= 3
  AND engagement_score >= 80
  AND payment_delay_count = 0;

-- 28. Compare combined groups using payment delays and service calls.
WITH bands AS (
    SELECT CASE WHEN payment_delay_count >= 2 THEN '2+ delays' ELSE '0-1 delays' END AS delay_group,
           CASE WHEN customer_service_calls >= 4 THEN '4+ service calls' ELSE '0-3 service calls' END AS call_group,
           churned
    FROM churn_customers
), counts AS (
    SELECT delay_group, call_group, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY delay_group, call_group
)
SELECT delay_group, call_group, customers, churned_customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / SUM(churned_customers) OVER (), 2) AS share_of_all_churn_pct
FROM counts ORDER BY delay_group, call_group;

-- 29. Compare product count and payment-delay bands.
WITH bands AS (
    SELECT CASE WHEN num_products >= 3 THEN '3+ products'
                WHEN num_products = 2 THEN '2 products'
                ELSE '1 product' END AS product_band,
           CASE WHEN payment_delay_count = 0 THEN '0 delays'
                WHEN payment_delay_count = 1 THEN '1 delay'
                ELSE '2+ delays' END AS delay_band,
           churned
    FROM churn_customers
), counts AS (
    SELECT product_band, delay_band, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY product_band, delay_band
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT product_band, delay_band, customers, churned_customers,
       ROUND(100.0 * customers / total_customers, 2) AS share_of_customers_pct,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct
FROM counts CROSS JOIN totals
    ORDER BY CASE product_band WHEN '1 product' THEN 1 WHEN '2 products' THEN 2 ELSE 3 END,
         CASE delay_band WHEN '0 delays' THEN 1 WHEN '1 delay' THEN 2 ELSE 3 END;

-- 30. Check whether card type has a different churn pattern across tenure bands.
WITH bands AS (
    SELECT card_type,
           CASE WHEN account_age_months < 12 THEN 'Under 1 year'
                WHEN account_age_months < 36 THEN '1 to under 3 years'
                WHEN account_age_months < 60 THEN '3 to under 5 years'
                WHEN account_age_months < 120 THEN '5 to under 10 years'
                ELSE '10+ years' END AS tenure_band,
           churned
    FROM churn_customers
), counts AS (
    SELECT card_type, tenure_band, COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM bands GROUP BY card_type, tenure_band
)
SELECT card_type, tenure_band, customers, churned_customers,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct
FROM counts
ORDER BY CASE card_type WHEN 'Standard' THEN 1 WHEN 'Silver' THEN 2 WHEN 'Gold' THEN 3 ELSE 4 END,
         CASE tenure_band WHEN 'Under 1 year' THEN 1 WHEN '1 to under 3 years' THEN 2
                          WHEN '3 to under 5 years' THEN 3 WHEN '5 to under 10 years' THEN 4 ELSE 5 END;

-- ======================================================================
-- PART F: DEEP DIVES, LEVEL BY LEVEL
-- ======================================================================

-- 31. High-churn deep dive: 2+ payment delays, then utilisation of 50% or more, then 3+ service calls.
WITH levels AS (
    SELECT 1 AS level_no, 'Level 1: payment delays >= 2' AS segment,
           COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM churn_customers WHERE payment_delay_count >= 2
    UNION ALL
    SELECT 2, 'Level 2: + utilisation >= 50%', COUNT(*), SUM(churned)
    FROM churn_customers WHERE payment_delay_count >= 2 AND utilization_ratio >= 0.5
    UNION ALL
    SELECT 3, 'Level 3: + service calls >= 3', COUNT(*), SUM(churned)
    FROM churn_customers WHERE payment_delay_count >= 2 AND utilization_ratio >= 0.5 AND customer_service_calls >= 3
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT level_no, segment, customers, churned_customers,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * customers / COALESCE(LAG(customers) OVER (ORDER BY level_no), total_customers), 2) AS share_of_parent_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct,
       CASE WHEN customers >= total_customers * 0.05 THEN 'Meets 5% size rule'
            ELSE 'Small subgroup; interpret carefully' END AS size_note
FROM levels CROSS JOIN totals
ORDER BY level_no;

-- 32. Low-churn deep dive: 3+ products, then engagement score of 80 or more, then no payment delays.
WITH levels AS (
    SELECT 1 AS level_no, 'Level 1: products >= 3' AS segment,
           COUNT(*) AS customers, SUM(churned) AS churned_customers
    FROM churn_customers WHERE num_products >= 3
    UNION ALL
    SELECT 2, 'Level 2: + engagement >= 80', COUNT(*), SUM(churned)
    FROM churn_customers WHERE num_products >= 3 AND engagement_score >= 80
    UNION ALL
    SELECT 3, 'Level 3: + 0 payment delays', COUNT(*), SUM(churned)
    FROM churn_customers WHERE num_products >= 3 AND engagement_score >= 80 AND payment_delay_count = 0
), totals AS (
    SELECT COUNT(*) AS total_customers, SUM(churned) AS total_churn FROM churn_customers
)
SELECT level_no, segment, customers, churned_customers,
       ROUND(100.0 * churned_customers / customers, 2) AS churn_rate_pct,
       ROUND(100.0 * customers / COALESCE(LAG(customers) OVER (ORDER BY level_no), total_customers), 2) AS share_of_parent_pct,
       ROUND(100.0 * churned_customers / total_churn, 2) AS share_of_all_churn_pct,
       CASE WHEN customers >= total_customers * 0.05 THEN 'Meets 5% size rule'
            ELSE 'Small subgroup; interpret carefully' END AS size_note
FROM levels CROSS JOIN totals
ORDER BY level_no;

-- ======================================================================
-- PART G: HIGH VS LOW, SIDE BY SIDE
-- ======================================================================

-- 33. Compare the high-priority group with the very stable group. No customer is in both (2+ delays vs 0 delays).
WITH cohorts AS (
    SELECT 'High: 2+ delays and utilisation 50%+' AS segment_name,
           age::numeric AS age_years, account_age_months::numeric AS tenure_months,
           income::numeric AS income, credit_limit::numeric AS credit_limit,
           utilization_ratio::numeric AS utilisation_ratio, monthly_spending::numeric AS monthly_spending,
           avg_transaction_amount::numeric AS average_transaction_amount,
           monthly_transactions::numeric AS monthly_transactions,
           customer_service_calls::numeric AS service_calls,
           payment_delay_count::numeric AS payment_delays,
           late_payment_amount::numeric AS late_payment_amount,
           app_logins_monthly::numeric AS monthly_app_logins,
           complaints_count::numeric AS complaints,
           support_satisfaction::numeric AS support_satisfaction,
           customer_value_score::numeric AS customer_value_score,
           num_products::numeric AS num_products,
           engagement_score::numeric AS engagement_score
    FROM churn_customers WHERE payment_delay_count >= 2 AND utilization_ratio >= 0.5
    UNION ALL
    SELECT 'Low: 3+ products, engagement 80+, 0 delays',
           age::numeric, account_age_months::numeric, income::numeric, credit_limit::numeric,
           utilization_ratio::numeric, monthly_spending::numeric, avg_transaction_amount::numeric,
           monthly_transactions::numeric, customer_service_calls::numeric, payment_delay_count::numeric,
           late_payment_amount::numeric, app_logins_monthly::numeric, complaints_count::numeric,
           support_satisfaction::numeric, customer_value_score::numeric, num_products::numeric,
           engagement_score::numeric
    FROM churn_customers WHERE num_products >= 3 AND engagement_score >= 80 AND payment_delay_count = 0
), long_values AS (
    SELECT c.segment_name, v.attribute, v.value
    FROM cohorts c
    CROSS JOIN LATERAL (VALUES
        ('Age (years)'::text, age_years), ('Tenure (months)', tenure_months), ('Income', income),
        ('Credit limit', credit_limit), ('Utilisation ratio', utilisation_ratio),
        ('Monthly spending', monthly_spending), ('Average transaction amount', average_transaction_amount),
        ('Monthly transactions', monthly_transactions), ('Service calls', service_calls),
        ('Payment delays', payment_delays), ('Late payment amount', late_payment_amount),
        ('Monthly app logins', monthly_app_logins), ('Complaints', complaints),
        ('Support satisfaction', support_satisfaction), ('Customer value score', customer_value_score),
        ('Products held', num_products), ('Engagement score', engagement_score)
    ) AS v(attribute, value)
), averages AS (
    SELECT attribute,
           AVG(value) FILTER (WHERE segment_name = 'High: 2+ delays and utilisation 50%+') AS high_average,
           AVG(value) FILTER (WHERE segment_name = 'Low: 3+ products, engagement 80+, 0 delays') AS low_average
    FROM long_values GROUP BY attribute
)
SELECT attribute, ROUND(high_average, 2) AS high_group_average,
       ROUND(low_average, 2) AS low_group_average,
       ROUND(100.0 * ABS(high_average - low_average) / NULLIF(ABS(low_average), 0), 2) AS relative_difference_pct,
       CASE WHEN low_average = 0 THEN 'Not meaningful (low-group value is zero)'
            WHEN 100.0 * ABS(high_average - low_average) / ABS(low_average) >= 20 THEN 'Material difference'
            ELSE 'Smaller observation' END AS finding
FROM averages ORDER BY attribute;
