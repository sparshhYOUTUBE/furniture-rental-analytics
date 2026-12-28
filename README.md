# Furniture Rental Business Analytics

**Category: Data Analytics** | SQL | Advanced Excel | Business Insights

Analysis of a furniture-rental business: revenue trends, city and category performance, overdue rentals, repeat customers and channel performance — using SQL for querying and Advanced Excel for dashboard reporting.

> **Data note:** The dataset is synthetic (generated for this portfolio project, seed 42) and clearly labelled as such. It is not real company data. 63 cells were intentionally made messy (extra spaces, inconsistent casing) to demonstrate data cleaning.

## Dataset

- **1,200 rental records**, Jan–Dec 2025, **841 unique customers**
- **7 cities:** Gurugram, Delhi, Bengaluru, Mumbai, Pune, Hyderabad, Jaipur
- **6 categories:** sofa, bed, dining, appliance and more
- Fields: customer, city, category, product, start date, tenure, monthly rent, deposit, status (active/returned/overdue), acquisition channel

## Key findings (synthetic data)

- Total contract value **₹153.92 lakh**; average monthly rent **₹1,238**; average contract value **₹12,827**; average tenure **10.4 months**
- **Gurugram** is the largest market: 343 rentals, **27.7%** of contract value; top 3 cities = 61.5%
- **Sofas** drive value: 308 rentals but **32.5%** of contract value; top product L-Shaped Sofa = ₹23.12 lakh (15.0%)
- **Overdue rate 8.7%** overall (104 rentals) — Hyderabad 11.8% and Mumbai 11.6% vs Pune 5.6%; appliances highest overdue category (11.0%)
- **Repeat customers: 31.5%** (265 of 841)
- 12+ month tenures are 46.0% of rentals but **67.6%** of contract value
- Full insight list with recommendations: [INSIGHTS.md](INSIGHTS.md)

## Contents

- `data/rentals.csv` — the synthetic dataset
- `sql/analysis_queries.sql` — 12 SQLite queries (monthly trend, revenue by city/category, status mix, averages/AOV, repeat customers with CTE, top customers, channel performance, tenure, overdue by city/category, top products). Cleaning via `TRIM`/`LOWER`+`CASE`.
- `sql/query_results.md` — actual executed outputs for all 12 queries
- `Furniture_Rental_Analytics.xlsx` — Excel workbook: README, Raw_Data (1,200 rows), Cleaned_Data (live `TRIM`/`PROPER` cleaning formulas + derived contract value, start month, end date, overdue flag), Dashboard (11 KPI cells, city/category/channel/month summary tables with live `SUMIFS`/`COUNTIFS`/`AVERAGEIFS` formulas, 3 charts)
- `INSIGHTS.md` — 8 insights tied to verified numbers, recommendations, limitations, and the GenAI-assisted workflow with manual verification

## Verification

All 12 SQL queries were executed against the CSV in SQLite. The Excel workbook was recalculated headlessly with **0 formula errors**, and dashboard KPIs match the SQL results exactly (1,200 rentals, 841 customers, ₹1,53,91,800 total contract value, 104 overdue).

## Skills demonstrated

SQL (aggregation, GROUP BY, CTEs, CASE, data cleaning), Advanced Excel (SUMIFS/COUNTIFS/AVERAGEIFS, dashboard design, charts), KPI reporting, insight generation, GenAI tools for drafting queries with execution-based verification of every number.
