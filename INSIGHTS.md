# Insights — Furniture Rental Business Analytics

> **Synthetic sample data** — 1,200 generated rental records (start dates Jan–Dec 2025),
> 841 unique customers, 7 cities, 6 categories. This is **not real Cityfurnish data**.
> Every number below comes from `sql/query_results.md` (queries actually executed in SQLite)
> and cross-checks against the Excel Dashboard in `Furniture_Rental_Analytics.xlsx`.
> "Total contract value" = `monthly_rent × tenure_months` (full contracted value of rentals
> started in a period — not recognised monthly revenue). Overall: **₹153.92 lakh** total contract
> value, avg monthly rent **₹1,238**, avg contract value (AOV)
> **₹12,827**, avg tenure **10.4 months** (Q5).

## 1. Gurugram is the biggest market; top 3 cities = 61.5% of contract value
Gurugram alone accounts for 343 rentals and ₹42.68 lakh
(27.7% of contract value), followed by Delhi (18.5%) and Bengaluru (15.3%) (Q2).
**Recommendation:** prioritise inventory depth and delivery capacity in Gurugram/Delhi/Bengaluru;
treat Jaipur (6.2%) and Hyderabad (8.1%) as growth markets rather than core revenue drivers.

## 2. Sofas drive revenue out of proportion to their volume
Sofa is 308 of 1,200 rentals (25.7%) but 32.5% of
contract value (₹50.04 lakh), because its avg monthly rent
(₹1,597) is the highest of any category (Q3). The single top product is the
L-Shaped Sofa: 106 rentals, ₹23.11 lakh
(15.0% of all contract value) (Q12).
**Recommendation:** protect sofa availability/quality first — a stock-out here costs more revenue
than in any other category; bundle workstation items (only 5.2% of value) as add-ons instead of
selling them standalone.

## 3. Demand grew through the year; October was the peak month
Rentals started rose from 269 in Q1 to 328 in Q4, and contract value from ₹32.86 lakh to
₹43.31 lakh (+31.8%). October 2025 was the strongest single month
(141 rentals, ₹18.16 lakh) (Q1). *(In synthetic data this pattern is built in — the point is the
method: month-wise trend + quarter comparison.)*
**Recommendation:** plan inventory procurement and marketing spend ahead of the Sep–Oct peak;
investigate the Feb/Apr dips (70 and 71 rentals) before assuming seasonality.

## 4. Overdue rentals are 8.7% overall, but concentrated in Hyderabad & Mumbai
104 of 1,200 rentals are overdue (8.7%); 888 are active (74.0%) and 208 returned (17.3%) (Q4).
By city, Hyderabad (11.8%) and Mumbai (11.6%) are roughly double Pune (5.6%); Gurugram sits at
8.5% (Q10). Deposits held against overdue rentals total ₹260,800 (Q11).
**Recommendation:** tighten reminder/collection follow-up in Hyderabad and Mumbai first; review
whether deposit levels there cover the risk before scaling those markets.

## 5. Appliances have the highest overdue rate by category
Appliance rentals are overdue 11.0% of the time (26 of 237), vs Sofa 9.1%, Bed 8.7% and
Workstation only 4.2% (Q11).
**Recommendation:** add a mid-tenure check-in / service visit for appliances — it doubles as a
payment reminder and may cut overdue cases in the riskiest category.

## 6. Organic Search + Google Ads bring half the rentals; Partner quality is mixed
Organic Search (309 rentals, 25.8%) and Google Ads (294, 24.5%) together supply 50.3% of rentals.
Partner channel has the highest avg contract value (₹13,673) but also the highest overdue rate
(12.2%); Organic Search has the lowest overdue rate (7.4%) (Q8).
**Recommendation:** keep investing in organic/SEO (volume + best payment behaviour); audit partner
onboarding/verification before expanding that channel, despite its higher ticket size.

## 7. Longer tenures are where the money is
12 months is the most popular tenure (329 rentals, 27.4%). Rentals of 12+ months are
552 of 1,200 (46.0%) but ₹104.09 lakh — 67.6% of contract
value (Q9). Avg monthly rent barely changes with tenure (₹1,215–₹1,276), so customers are not
getting a meaningful long-tenure discount in this data.
**Recommendation:** introduce/test a small 18–24 month discount or free-delivery perk — shifting
even a few 6-month customers (277 rentals) to 12+ months locks in disproportionate revenue.

## 8. About 1 in 3 customers rents again
265 of 841 unique customers (31.5%) have more than one rental;
avg rentals per customer is 1.43, max is
6 (Q6).
**Recommendation:** a repeat-customer offer (e.g. deposit waiver on the 2nd item) targets a proven
segment; track repeat rate monthly as a retention KPI alongside new rentals.

## Limitations (say this honestly in interviews)
- Synthetic data: patterns (growth, city mix, overdue rates) were generated, not observed.
- Contract value ≠ recognised revenue; a real P&L view would spread rent across tenure months
  and subtract delivery, maintenance, damage and acquisition costs (not in this dataset).
- No cost/CAC data, so channel analysis covers volume/quality, not profitability.

## GenAI workflow — how it was used, and how outputs were verified
- **Drafting:** GenAI tools can draft SQL query structure, Excel formula patterns and report
  outlines from a plain-English business question (e.g. "overdue rate by city").
- **Verification (done for every number here):** each SQL query was actually executed against the
  CSV in SQLite and the real output saved in `sql/query_results.md`; the Excel Dashboard was
  recalculated in LibreOffice and its KPIs matched SQL (1,200 rentals, 841 customers,
  ₹153.92 lakh contract value, 104 overdue); group totals were checked to sum back to 1,200.
- **Cleaning check:** the raw data contains 63 intentionally messy cells
  (city lowercase ×14, city extra spaces ×13, city UPPERCASE ×8, category spaces+lowercase ×20, product trailing spaces ×8); queries/workbook clean them with
  TRIM/LOWER/CASE (SQL) and TRIM/PROPER (Excel) so e.g. ` gurugram ` and `GURUGRAM` group as Gurugram.
- **Rule followed:** no AI-generated number was reported without running it; no real company or
  customer data was shared with any tool — the dataset is synthetic.
