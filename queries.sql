-- Q1: Which industries have the strongest asset growth?
WITH cohort AS (
 SELECT NULLIF(c.industry,'') AS cohort, g.growth_pct
 FROM growth g JOIN companies c USING(company_number)
 WHERE g.fiscal_year=2024 AND g.next_year=2025
), ranked AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY cohort ORDER BY growth_pct) AS rn,
 COUNT(*) OVER(PARTITION BY cohort) AS n FROM cohort WHERE cohort IS NOT NULL
)
SELECT cohort, COUNT(*) AS companies, ROUND(AVG(growth_pct),2) AS mean_growth_pct,
 ROUND(AVG(CASE WHEN rn IN ((n+1)/2,(n+2)/2) THEN growth_pct END),2) AS median_growth_pct,
 ROUND(100.0*AVG(CASE WHEN growth_pct>0 THEN 1.0 ELSE 0.0 END),2) AS share_growing_pct
FROM ranked GROUP BY cohort HAVING COUNT(*)>=30 ORDER BY median_growth_pct DESC;

-- Q2: Which regions have the strongest asset growth?
WITH cohort AS (
 SELECT NULLIF(c.region,'') AS cohort, g.growth_pct
 FROM growth g JOIN companies c USING(company_number)
 WHERE g.fiscal_year=2024 AND g.next_year=2025
), ranked AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY cohort ORDER BY growth_pct) AS rn,
 COUNT(*) OVER(PARTITION BY cohort) AS n FROM cohort WHERE cohort IS NOT NULL
)
SELECT cohort, COUNT(*) AS companies, ROUND(AVG(growth_pct),2) AS mean_growth_pct,
 ROUND(AVG(CASE WHEN rn IN ((n+1)/2,(n+2)/2) THEN growth_pct END),2) AS median_growth_pct,
 ROUND(100.0*AVG(CASE WHEN growth_pct>0 THEN 1.0 ELSE 0.0 END),2) AS share_growing_pct
FROM ranked GROUP BY cohort HAVING COUNT(*)>=30 ORDER BY median_growth_pct DESC;

-- Q3: Do younger companies grow faster?
WITH cohort AS (
 SELECT CASE WHEN c.incorporation_year BETWEEN 2020 AND 2024 THEN '0–4 years' WHEN c.incorporation_year BETWEEN 2015 AND 2019 THEN '5–9 years' WHEN c.incorporation_year BETWEEN 1800 AND 2014 THEN '10+ years' END AS cohort, g.growth_pct
 FROM growth g JOIN companies c USING(company_number)
 WHERE g.fiscal_year=2024 AND g.next_year=2025
), ranked AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY cohort ORDER BY growth_pct) AS rn,
 COUNT(*) OVER(PARTITION BY cohort) AS n FROM cohort WHERE cohort IS NOT NULL
)
SELECT cohort, COUNT(*) AS companies, ROUND(AVG(growth_pct),2) AS mean_growth_pct,
 ROUND(AVG(CASE WHEN rn IN ((n+1)/2,(n+2)/2) THEN growth_pct END),2) AS median_growth_pct,
 ROUND(100.0*AVG(CASE WHEN growth_pct>0 THEN 1.0 ELSE 0.0 END),2) AS share_growing_pct
FROM ranked GROUP BY cohort HAVING COUNT(*)>=30 ORDER BY median_growth_pct DESC;

-- Q4: Does company size relate to growth?
WITH cohort AS (
 SELECT CASE WHEN g.total_assets<100000 THEN 'Under £100k' WHEN g.total_assets<1000000 THEN '£100k–£1m' ELSE '£1m+' END AS cohort, g.growth_pct
 FROM growth g 
 WHERE g.fiscal_year=2024 AND g.next_year=2025
), ranked AS (
 SELECT *, ROW_NUMBER() OVER(PARTITION BY cohort ORDER BY growth_pct) AS rn,
 COUNT(*) OVER(PARTITION BY cohort) AS n FROM cohort WHERE cohort IS NOT NULL
)
SELECT cohort, COUNT(*) AS companies, ROUND(AVG(growth_pct),2) AS mean_growth_pct,
 ROUND(AVG(CASE WHEN rn IN ((n+1)/2,(n+2)/2) THEN growth_pct END),2) AS median_growth_pct,
 ROUND(100.0*AVG(CASE WHEN growth_pct>0 THEN 1.0 ELSE 0.0 END),2) AS share_growing_pct
FROM ranked GROUP BY cohort HAVING COUNT(*)>=30 ORDER BY median_growth_pct DESC;

-- Q5: Which companies grew in both consecutive years?
WITH consistent AS (
 SELECT company_number, COUNT(*) AS growth_years, MIN(growth_pct) AS weakest_growth_pct,
 MAX(CASE WHEN fiscal_year=2023 THEN total_assets END) AS starting_assets,
 MAX(CASE WHEN next_year=2025 THEN next_assets END) AS ending_assets
 FROM growth WHERE fiscal_year IN (2023,2024) GROUP BY company_number
 HAVING COUNT(*)=2 AND MIN(growth_pct)>0
)
SELECT c.legal_name, company_number, growth_years, ROUND(weakest_growth_pct,2) AS weakest_growth_pct,
 ROUND(100.0*(ending_assets-starting_assets)/starting_assets,2) AS two_year_growth_pct
FROM consistent JOIN companies c USING(company_number)
ORDER BY two_year_growth_pct DESC, company_number LIMIT 20;

-- Q6: Which industries have incomplete financial records?
SELECT c.industry AS cohort, COUNT(*) AS records,
 ROUND(100.0*AVG(a.turnover IS NULL),2) AS missing_turnover_pct,
 ROUND(100.0*AVG(a.profit IS NULL),2) AS missing_profit_pct,
 ROUND(100.0*AVG(a.total_assets IS NULL),2) AS missing_assets_pct
FROM accounts a JOIN companies c USING(company_number)
WHERE a.fiscal_year=2024 AND c.industry IS NOT NULL AND c.industry<>''
GROUP BY c.industry HAVING COUNT(*)>=30 ORDER BY missing_assets_pct DESC;