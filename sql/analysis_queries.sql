-- ============================================================
-- Furniture Rental Business Analytics — SQL analysis
-- SYNTHETIC sample data (generated for portfolio practice).
-- This is NOT real Cityfurnish or any company's data.
-- Table: rentals (loaded from ../data/rentals.csv, 1200 rows, Jan-Dec 2025 starts)
-- Dialect: SQLite (standard SQL, runs in SQLite via Python sqlite3)
-- Notes:
--  * "Total contract value" = monthly_rent * tenure_months (full contracted
--    value of rentals started in the period, not recognised monthly revenue).
--  * Raw data intentionally contains a few messy text values
--    (63 cells: city lowercase x14, city extra spaces x13, city UPPERCASE x8, category spaces+lowercase x20, product trailing spaces x8).
--    Queries clean them with TRIM()/LOWER() + CASE mapping.
-- ============================================================

-- Q1. Monthly trend — rentals started, contracted monthly rent, total contract value
SELECT strftime('%Y-%m', start_date) AS start_month,
       COUNT(*) AS rentals_started,
       SUM(monthly_rent) AS contracted_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr
FROM rentals
GROUP BY start_month
ORDER BY start_month;

-- Q2. Revenue by city (cleaned city names)
SELECT CASE LOWER(TRIM(city))
        WHEN 'gurugram' THEN 'Gurugram' WHEN 'delhi' THEN 'Delhi'
        WHEN 'bengaluru' THEN 'Bengaluru' WHEN 'mumbai' THEN 'Mumbai'
        WHEN 'pune' THEN 'Pune' WHEN 'hyderabad' THEN 'Hyderabad'
        WHEN 'jaipur' THEN 'Jaipur' ELSE TRIM(city) END AS city,
       COUNT(*) AS rentals,
       SUM(monthly_rent) AS contracted_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr,
       ROUND(100.0 * SUM(monthly_rent * tenure_months) /
             (SELECT SUM(monthly_rent * tenure_months) FROM rentals), 1) AS pct_of_contract_value
FROM rentals
GROUP BY 1
ORDER BY total_contract_value_inr DESC;

-- Q3. Revenue by category (cleaned category names)
SELECT CASE LOWER(TRIM(category))
        WHEN 'sofa' THEN 'Sofa' WHEN 'bed' THEN 'Bed' WHEN 'dining' THEN 'Dining'
        WHEN 'wardrobe' THEN 'Wardrobe' WHEN 'appliance' THEN 'Appliance'
        WHEN 'workstation' THEN 'Workstation' ELSE TRIM(category) END AS category,
       COUNT(*) AS rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr,
       ROUND(100.0 * SUM(monthly_rent * tenure_months) /
             (SELECT SUM(monthly_rent * tenure_months) FROM rentals), 1) AS pct_of_contract_value
FROM rentals
GROUP BY 1
ORDER BY total_contract_value_inr DESC;

-- Q4. Status mix — active vs returned vs overdue
SELECT status,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       SUM(monthly_rent) AS contracted_monthly_rent_inr,
       SUM(deposit) AS total_deposit_inr
FROM rentals
GROUP BY status
ORDER BY rentals DESC;

-- Q5. Headline averages — monthly rent, contract value (AOV), tenure, deposit
SELECT COUNT(*) AS total_rentals,
       COUNT(DISTINCT customer_id) AS unique_customers,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       ROUND(AVG(monthly_rent * tenure_months),0) AS avg_contract_value_aov_inr,
       ROUND(AVG(tenure_months),1) AS avg_tenure_months,
       ROUND(AVG(deposit),0) AS avg_deposit_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals;

-- Q6. Repeat customers
WITH per_customer AS (
    SELECT customer_id, COUNT(*) AS rentals,
           SUM(monthly_rent * tenure_months) AS contract_value_inr
    FROM rentals GROUP BY customer_id
)
SELECT COUNT(*) AS unique_customers,
       SUM(CASE WHEN rentals > 1 THEN 1 ELSE 0 END) AS repeat_customers,
       ROUND(100.0 * SUM(CASE WHEN rentals > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_customer_pct,
       MAX(rentals) AS max_rentals_by_one_customer,
       ROUND(AVG(rentals),2) AS avg_rentals_per_customer
FROM per_customer;

-- Q7. Top 10 customers by total contract value
SELECT customer_id,
       COUNT(*) AS rentals,
       GROUP_CONCAT(DISTINCT CASE LOWER(TRIM(city))
        WHEN 'gurugram' THEN 'Gurugram' WHEN 'delhi' THEN 'Delhi'
        WHEN 'bengaluru' THEN 'Bengaluru' WHEN 'mumbai' THEN 'Mumbai'
        WHEN 'pune' THEN 'Pune' WHEN 'hyderabad' THEN 'Hyderabad'
        WHEN 'jaipur' THEN 'Jaipur' ELSE TRIM(city) END) AS cities,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals
GROUP BY customer_id
ORDER BY total_contract_value_inr DESC
LIMIT 10;

-- Q8. Acquisition channel performance
SELECT acquisition_channel,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       ROUND(AVG(monthly_rent * tenure_months),0) AS avg_contract_value_inr,
       ROUND(100.0 * SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) / COUNT(*), 1) AS overdue_pct
FROM rentals
GROUP BY acquisition_channel
ORDER BY rentals DESC;

-- Q9. Tenure analysis
SELECT tenure_months,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals
GROUP BY tenure_months
ORDER BY tenure_months;

-- Q10. Overdue rate by city
SELECT CASE LOWER(TRIM(city))
        WHEN 'gurugram' THEN 'Gurugram' WHEN 'delhi' THEN 'Delhi'
        WHEN 'bengaluru' THEN 'Bengaluru' WHEN 'mumbai' THEN 'Mumbai'
        WHEN 'pune' THEN 'Pune' WHEN 'hyderabad' THEN 'Hyderabad'
        WHEN 'jaipur' THEN 'Jaipur' ELSE TRIM(city) END AS city,
       COUNT(*) AS rentals,
       SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) AS overdue_rentals,
       ROUND(100.0 * SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) / COUNT(*), 1) AS overdue_pct
FROM rentals
GROUP BY 1
ORDER BY overdue_pct DESC;

-- Q11. Overdue rate by category
SELECT CASE LOWER(TRIM(category))
        WHEN 'sofa' THEN 'Sofa' WHEN 'bed' THEN 'Bed' WHEN 'dining' THEN 'Dining'
        WHEN 'wardrobe' THEN 'Wardrobe' WHEN 'appliance' THEN 'Appliance'
        WHEN 'workstation' THEN 'Workstation' ELSE TRIM(category) END AS category,
       COUNT(*) AS rentals,
       SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) AS overdue_rentals,
       ROUND(100.0 * SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) / COUNT(*), 1) AS overdue_pct,
       SUM(CASE WHEN status='overdue' THEN deposit ELSE 0 END) AS deposit_on_overdue_inr
FROM rentals
GROUP BY 1
ORDER BY overdue_pct DESC;

-- Q12. Top 10 products by contract value
SELECT TRIM(product) AS product,
       COUNT(*) AS rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals
GROUP BY TRIM(product)
ORDER BY total_contract_value_inr DESC
LIMIT 10;

