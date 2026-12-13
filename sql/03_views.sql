-- ============================================================
-- 03_views.sql
-- Saved queries (views) for the Power BI fraud dashboard.
-- Run after 01_cleaning_and_setup.sql.
-- labelled_txns = transactions marked as fraud or not fraud
-- fraud_txns    = transactions marked as fraud
-- ============================================================

-- 1. Fraud by merchant category (type of store)
CREATE OR REPLACE VIEW v_fraud_by_category AS
SELECT m.description AS category,
       COUNT(*) AS labelled_txns,
       COUNT(*) FILTER (WHERE f.is_fraud = 'Yes') AS fraud_txns,
       ROUND(100.0 * COUNT(*) FILTER (WHERE f.is_fraud = 'Yes') / COUNT(*), 3) AS fraud_pct
FROM transactions t
JOIN fraud_labels f ON f.id = t.id
JOIN mcc_codes m    ON m.mcc = t.mcc
GROUP BY m.description;

-- 2. Fraud by payment type (online, chip, swipe) and amount
CREATE OR REPLACE VIEW v_fraud_by_channel_amount AS
SELECT t.use_chip AS channel,
       CASE WHEN t.amount < 0   THEN '0 refund'
            WHEN t.amount < 20  THEN '1 under 20'
            WHEN t.amount < 100 THEN '2 20-100'
            WHEN t.amount < 500 THEN '3 100-500'
            ELSE '4 500+' END AS amount_band,
       COUNT(*) AS labelled_txns,
       COUNT(*) FILTER (WHERE f.is_fraud = 'Yes') AS fraud_txns
FROM transactions t
JOIN fraud_labels f ON f.id = t.id
GROUP BY 1, 2;

-- 3. Number of transactions and total amount per month
CREATE OR REPLACE VIEW v_monthly_spend AS
SELECT DATE_TRUNC('month', date)::date AS month,
       COUNT(*)    AS txns,
       SUM(amount) AS total
FROM transactions
GROUP BY 1;

-- 4. Fraud per month
-- LEFT JOIN keeps unlabelled transactions in the total count.
CREATE OR REPLACE VIEW v_monthly_fraud AS
SELECT DATE_TRUNC('month', t.date)::date AS month,
       COUNT(*)    AS txns,
       COUNT(f.id) AS labelled_txns,
       COUNT(*) FILTER (WHERE f.is_fraud = 'Yes') AS fraud_txns
FROM transactions t
LEFT JOIN fraud_labels f ON f.id = t.id
GROUP BY 1;

-- 5. Fraud by customer age, credit score and income
CREATE OR REPLACE VIEW v_fraud_customer AS
SELECT CASE WHEN u.current_age < 25 THEN '1 under 25'
            WHEN u.current_age < 35 THEN '2 25-34'
            WHEN u.current_age < 50 THEN '3 35-49'
            WHEN u.current_age < 65 THEN '4 50-64'
            ELSE '5 65+' END AS age_band,
       CASE WHEN u.credit_score < 580 THEN '1 Poor'
            WHEN u.credit_score < 670 THEN '2 Fair'
            WHEN u.credit_score < 740 THEN '3 Good'
            ELSE '4 Very good+' END AS credit_band,
       CASE WHEN u.yearly_income < 30000  THEN '1 under 30k'
            WHEN u.yearly_income < 60000  THEN '2 30-60k'
            WHEN u.yearly_income < 100000 THEN '3 60-100k'
            ELSE '4 100k+' END AS income_band,
       COUNT(*)    AS txns,
       COUNT(f.id) AS labelled_txns,
       COUNT(*) FILTER (WHERE f.is_fraud = 'Yes') AS fraud_txns
FROM transactions t
LEFT JOIN fraud_labels f ON f.id = t.id
JOIN users u ON u.id = t.client_id
GROUP BY 1, 2, 3;
