
-- =============================================================================
-- Bank Marketing: Campaign Conversion Analysis (PostgreSQL)
-- Question: which clients say yes to a term deposit, and how do the number of
--           calls, the contact channel and timing relate to conversion?
-- Data: Bank Marketing dataset (Moro, Rita & Cortez, 2014), UCI Machine Learning
--       Repository, CC BY 4.0. File: bank-additional-full.csv (41,188 rows).
--       Phone campaigns of a Portuguese bank. The data file is not included here.
--
-- How to use: run the queries one at a time (highlight, then F5).
-- Notes:
--   * One row = one client contact. Outcome column y: 'yes' = subscribed.
--   * duration (call length) is NOT used: it is only known after the call, so it
--     cannot explain who says yes.
--   * Missing values are stored as the text 'unknown', not as NULL.
--   * This is a diagnostic analysis of one table. There is no customer ID, so no
--     cohort or retention analysis is possible.
-- =============================================================================
 
 
-- =============================================================================
-- 0. SETUP (run once)
-- Import bank-additional-full.csv with: Format csv, Header ON, Delimiter ';',
-- Quote '"', Encoding UTF8.
-- =============================================================================
 
CREATE TABLE IF NOT EXISTS bank_marketing (
    age              INTEGER,
    job              TEXT,
    marital          TEXT,
    education        TEXT,
    "default"        TEXT,
    housing          TEXT,
    loan             TEXT,
    contact          TEXT,
    month            TEXT,
    day_of_week      TEXT,
    duration         INTEGER,
    campaign         INTEGER,
    pdays            INTEGER,
    previous         INTEGER,
    poutcome         TEXT,
    "emp.var.rate"   NUMERIC(6,2),
    "cons.price.idx" NUMERIC(6,3),
    "cons.conf.idx"  NUMERIC(6,2),
    euribor3m        NUMERIC(6,3),
    "nr.employed"    NUMERIC(7,1),
    y                TEXT
);
 
 
-- =============================================================================
-- 1. DATA CHECKS
-- =============================================================================
 
-- Row count (expected: 41,188)
SELECT COUNT(*) FROM bank_marketing;
 
-- Overall conversion (expected: 4,640 yes = 11.27%)
SELECT COUNT(*) AS total_rows,
       COUNT(*) FILTER (WHERE y = 'yes') AS conversions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing;
 
-- Real NULLs in the key columns (expected: 0)
SELECT COUNT(*) FILTER (WHERE job IS NULL OR y IS NULL) AS null_key_rows
FROM bank_marketing;
 
-- Missing values are coded as the text 'unknown' (expected: job 330, marital 80,
-- education 1,731, default 8,597, housing 990, loan 990)
SELECT COUNT(*) FILTER (WHERE job = 'unknown')       AS job_unknown,
       COUNT(*) FILTER (WHERE marital = 'unknown')   AS marital_unknown,
       COUNT(*) FILTER (WHERE education = 'unknown') AS education_unknown,
       COUNT(*) FILTER (WHERE "default" = 'unknown') AS default_unknown,
       COUNT(*) FILTER (WHERE housing = 'unknown')   AS housing_unknown,
       COUNT(*) FILTER (WHERE loan = 'unknown')      AS loan_unknown
FROM bank_marketing;
 
 
-- =============================================================================
-- 2. CONVERSION BY CLIENT SEGMENT
-- =============================================================================
 
-- 2a. Age band (ordered young to old). Note: the 60+ group is small (1,193 contacts).
SELECT CASE
           WHEN age < 30 THEN 'Under 30'
           WHEN age BETWEEN 30 AND 44 THEN '30-44'
           WHEN age BETWEEN 45 AND 59 THEN '45-59'
           ELSE '60+'
       END AS age_band,
       COUNT(*) AS contacts,
       COUNT(*) FILTER (WHERE y = 'yes') AS conversions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
ORDER BY MIN(age);
 
-- 2b. Job (groups under 30 contacts are excluded; 'unknown' kept and visible)
SELECT job,
       COUNT(*) AS contacts,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
HAVING COUNT(*) >= 30
ORDER BY conv_rate_pct DESC;
 
-- 2c. Education
SELECT education,
       COUNT(*) AS contacts,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
HAVING COUNT(*) >= 30
ORDER BY conv_rate_pct DESC;
 
 
-- =============================================================================
-- 3. PREVIOUS OUTCOME AND CALL FATIGUE
-- poutcome = result of the previous campaign ('nonexistent' = never contacted).
-- campaign = number of contacts to this client in the current campaign.
-- =============================================================================
 
-- 3a. Conversion by previous outcome
SELECT poutcome,
       COUNT(*) AS contacts,
       COUNT(*) FILTER (WHERE y = 'yes') AS conversions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
ORDER BY conv_rate_pct DESC;
 
-- 3b. Previous outcome x number of calls (call fatigue).
-- The 'success' group with 4+ calls is small (105 contacts): read with care.
SELECT poutcome,
       CASE WHEN campaign >= 4 THEN '4+' ELSE campaign::TEXT END AS call_bucket,
       COUNT(*) AS contacts,
       COUNT(*) FILTER (WHERE y = 'yes') AS conversions,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1, 2
ORDER BY poutcome, call_bucket;
 
 
-- =============================================================================
-- 4. CHANNEL AND TIMING
-- Caution: months and channels are confounded (for example telephone dominates
-- May). Months with very few contacts show high rates; that is not evidence that
-- those are the best months to call.
-- =============================================================================
 
-- 4a. Contact channel
SELECT contact,
       COUNT(*) AS contacts,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
ORDER BY conv_rate_pct DESC;
 
-- 4b. Month (calendar order; the data has no January or February)
SELECT month,
       COUNT(*) AS contacts,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct
FROM bank_marketing
GROUP BY 1
ORDER BY CASE month
             WHEN 'mar' THEN 3  WHEN 'apr' THEN 4  WHEN 'may' THEN 5
             WHEN 'jun' THEN 6  WHEN 'jul' THEN 7  WHEN 'aug' THEN 8
             WHEN 'sep' THEN 9  WHEN 'oct' THEN 10 WHEN 'nov' THEN 11
             WHEN 'dec' THEN 12
         END;
 
-- 4c. Channel x month, with a flag for small samples
SELECT contact,
       month,
       COUNT(*) AS contacts,
       ROUND(100.0 * COUNT(*) FILTER (WHERE y = 'yes') / COUNT(*), 2) AS conv_rate_pct,
       CASE WHEN COUNT(*) < 100 THEN 'small sample' ELSE '' END AS note
FROM bank_marketing
GROUP BY 1, 2
ORDER BY contacts DESC;