# SQL Query Results — Furniture Rental Business Analytics

> **Synthetic sample data** (1,200 generated rental records, start dates Jan–Dec 2025).
> Not real Cityfurnish data. Every number below is the actual output of running
> `analysis_queries.sql` against `../data/rentals.csv` in SQLite (Python `sqlite3`).
> "Total contract value" = `monthly_rent × tenure_months`.
> Messy values intentionally present in raw data and cleaned in queries: 63 cells
> (city lowercase ×14, city extra spaces ×13, city UPPERCASE ×8, category spaces+lowercase ×20, product trailing spaces ×8).


## Q1. Monthly trend — rentals started, contracted monthly rent, total contract value

```sql
SELECT strftime('%Y-%m', start_date) AS start_month,
       COUNT(*) AS rentals_started,
       SUM(monthly_rent) AS contracted_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr
FROM rentals
GROUP BY start_month
ORDER BY start_month;
```

| start_month | rentals_started | contracted_monthly_rent_inr | total_contract_value_inr | avg_monthly_rent_inr |
|---|---|---|---|---|
| 2025-01 | 85 | 98,750 | 985,200 | 1,162.0 |
| 2025-02 | 70 | 90,050 | 936,000 | 1,286.0 |
| 2025-03 | 114 | 136,050 | 1,365,150 | 1,193.0 |
| 2025-04 | 71 | 84,250 | 939,150 | 1,187.0 |
| 2025-05 | 95 | 121,050 | 1,141,950 | 1,274.0 |
| 2025-06 | 112 | 137,450 | 1,415,550 | 1,227.0 |
| 2025-07 | 101 | 131,100 | 1,263,600 | 1,298.0 |
| 2025-08 | 103 | 125,150 | 1,425,600 | 1,215.0 |
| 2025-09 | 121 | 158,500 | 1,588,500 | 1,310.0 |
| 2025-10 | 141 | 169,700 | 1,816,350 | 1,204.0 |
| 2025-11 | 94 | 119,500 | 1,318,350 | 1,271.0 |
| 2025-12 | 93 | 113,600 | 1,196,400 | 1,222.0 |

## Q2. Revenue by city (cleaned city names)

```sql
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
```

| city | rentals | contracted_monthly_rent_inr | total_contract_value_inr | pct_of_contract_value |
|---|---|---|---|---|
| Gurugram | 343 | 426,750 | 4,268,100 | 27.7 |
| Delhi | 209 | 258,350 | 2,846,100 | 18.5 |
| Bengaluru | 187 | 227,050 | 2,355,150 | 15.3 |
| Mumbai | 172 | 215,800 | 2,076,450 | 13.5 |
| Pune | 125 | 156,900 | 1,653,300 | 10.7 |
| Hyderabad | 93 | 115,250 | 1,242,600 | 8.1 |
| Jaipur | 71 | 85,050 | 950,100 | 6.2 |

## Q3. Revenue by category (cleaned category names)

```sql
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
```

| category | rentals | avg_monthly_rent_inr | total_contract_value_inr | pct_of_contract_value |
|---|---|---|---|---|
| Sofa | 308 | 1,597.0 | 5,004,450 | 32.5 |
| Bed | 253 | 1,262.0 | 3,376,650 | 21.9 |
| Appliance | 237 | 1,307.0 | 3,302,100 | 21.5 |
| Dining | 145 | 1,194.0 | 1,600,350 | 10.4 |
| Wardrobe | 137 | 881.0 | 1,311,450 | 8.5 |
| Workstation | 120 | 586.0 | 796,800 | 5.2 |

## Q4. Status mix — active vs returned vs overdue

```sql
SELECT status,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       SUM(monthly_rent) AS contracted_monthly_rent_inr,
       SUM(deposit) AS total_deposit_inr
FROM rentals
GROUP BY status
ORDER BY rentals DESC;
```

| status | rentals | pct_of_rentals | contracted_monthly_rent_inr | total_deposit_inr |
|---|---|---|---|---|
| active | 888 | 74.0 | 1,096,350 | 2,165,300 |
| returned | 208 | 17.3 | 256,100 | 516,700 |
| overdue | 104 | 8.7 | 132,700 | 260,800 |

## Q5. Headline averages — monthly rent, contract value (AOV), tenure, deposit

```sql
SELECT COUNT(*) AS total_rentals,
       COUNT(DISTINCT customer_id) AS unique_customers,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       ROUND(AVG(monthly_rent * tenure_months),0) AS avg_contract_value_aov_inr,
       ROUND(AVG(tenure_months),1) AS avg_tenure_months,
       ROUND(AVG(deposit),0) AS avg_deposit_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals;
```

| total_rentals | unique_customers | avg_monthly_rent_inr | avg_contract_value_aov_inr | avg_tenure_months | avg_deposit_inr | total_contract_value_inr |
|---|---|---|---|---|---|---|
| 1,200 | 841 | 1,238.0 | 12,827.0 | 10.4 | 2,452.0 | 15,391,800 |

## Q6. Repeat customers

```sql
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
```

| unique_customers | repeat_customers | repeat_customer_pct | max_rentals_by_one_customer | avg_rentals_per_customer |
|---|---|---|---|---|
| 841 | 265 | 31.5 | 6 | 1.43 |

## Q7. Top 10 customers by total contract value

```sql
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
```

| customer_id | rentals | cities | total_contract_value_inr |
|---|---|---|---|
| CUST-0123 | 6 | Bengaluru,Pune,Gurugram | 86,850 |
| CUST-0645 | 6 | Delhi,Bengaluru,Gurugram | 79,950 |
| CUST-1362 | 4 | Mumbai,Delhi,Pune | 79,200 |
| CUST-0193 | 2 | Delhi,Pune | 73,200 |
| CUST-1588 | 4 | Mumbai,Bengaluru,Pune,Gurugram | 66,000 |
| CUST-0173 | 4 | Gurugram,Jaipur,Bengaluru,Mumbai | 65,250 |
| CUST-0727 | 3 | Bengaluru,Hyderabad,Gurugram | 64,800 |
| CUST-1709 | 2 | Pune,Gurugram | 64,200 |
| CUST-0166 | 4 | Hyderabad,Mumbai,Gurugram,Jaipur | 64,050 |
| CUST-1220 | 2 | Gurugram | 63,300 |

## Q8. Acquisition channel performance

```sql
SELECT acquisition_channel,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       ROUND(AVG(monthly_rent * tenure_months),0) AS avg_contract_value_inr,
       ROUND(100.0 * SUM(CASE WHEN status='overdue' THEN 1 ELSE 0 END) / COUNT(*), 1) AS overdue_pct
FROM rentals
GROUP BY acquisition_channel
ORDER BY rentals DESC;
```

| acquisition_channel | rentals | pct_of_rentals | avg_monthly_rent_inr | avg_contract_value_inr | overdue_pct |
|---|---|---|---|---|---|
| Organic Search | 309 | 25.8 | 1,232.0 | 12,888.0 | 7.4 |
| Google Ads | 294 | 24.5 | 1,220.0 | 12,565.0 | 7.8 |
| Instagram | 194 | 16.2 | 1,258.0 | 12,820.0 | 8.8 |
| Referral | 174 | 14.5 | 1,219.0 | 13,199.0 | 8.6 |
| Partner | 123 | 10.3 | 1,293.0 | 13,673.0 | 12.2 |
| Direct | 106 | 8.8 | 1,233.0 | 11,791.0 | 10.4 |

## Q9. Tenure analysis

```sql
SELECT tenure_months,
       COUNT(*) AS rentals,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM rentals), 1) AS pct_of_rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals
GROUP BY tenure_months
ORDER BY tenure_months;
```

| tenure_months | rentals | pct_of_rentals | avg_monthly_rent_inr | total_contract_value_inr |
|---|---|---|---|---|
| 3 | 171 | 14.3 | 1,223.0 | 627,150 |
| 6 | 277 | 23.1 | 1,276.0 | 2,121,000 |
| 9 | 200 | 16.7 | 1,241.0 | 2,234,250 |
| 12 | 329 | 27.4 | 1,223.0 | 4,827,600 |
| 18 | 130 | 10.8 | 1,215.0 | 2,842,200 |
| 24 | 93 | 7.8 | 1,227.0 | 2,739,600 |

## Q10. Overdue rate by city

```sql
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
```

| city | rentals | overdue_rentals | overdue_pct |
|---|---|---|---|
| Hyderabad | 93 | 11 | 11.8 |
| Mumbai | 172 | 20 | 11.6 |
| Jaipur | 71 | 7 | 9.9 |
| Gurugram | 343 | 29 | 8.5 |
| Delhi | 209 | 17 | 8.1 |
| Bengaluru | 187 | 13 | 7.0 |
| Pune | 125 | 7 | 5.6 |

## Q11. Overdue rate by category

```sql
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
```

| category | rentals | overdue_rentals | overdue_pct | deposit_on_overdue_inr |
|---|---|---|---|---|
| Appliance | 237 | 26 | 11.0 | 60,400 |
| Sofa | 308 | 28 | 9.1 | 87,200 |
| Dining | 145 | 13 | 9.0 | 29,800 |
| Bed | 253 | 22 | 8.7 | 61,500 |
| Wardrobe | 137 | 10 | 7.3 | 17,000 |
| Workstation | 120 | 5 | 4.2 | 4,900 |

## Q12. Top 10 products by contract value

```sql
SELECT TRIM(product) AS product,
       COUNT(*) AS rentals,
       ROUND(AVG(monthly_rent),0) AS avg_monthly_rent_inr,
       SUM(monthly_rent * tenure_months) AS total_contract_value_inr
FROM rentals
GROUP BY TRIM(product)
ORDER BY total_contract_value_inr DESC
LIMIT 10;
```

| product | rentals | avg_monthly_rent_inr | total_contract_value_inr |
|---|---|---|---|
| L-Shaped Sofa | 106 | 2,133.0 | 2,311,500 |
| King Size Bed | 103 | 1,610.0 | 1,790,400 |
| 3-Seater Fabric Sofa | 104 | 1,528.0 | 1,642,500 |
| 2-Seater Sofa | 98 | 1,089.0 | 1,050,450 |
| 6-Seater Dining Set | 82 | 1,368.0 | 1,018,950 |
| Double Door Refrigerator | 70 | 1,271.0 | 946,200 |
| Split AC 1.5 Ton | 45 | 1,963.0 | 931,050 |
| Queen Size Bed | 64 | 1,243.0 | 799,950 |
| 3-Door Wardrobe | 71 | 1,017.0 | 795,300 |
| Single Bed with Storage | 86 | 859.0 | 786,300 |
