PRAGMA foreign_keys = ON;
CREATE TABLE companies (
 company_number TEXT PRIMARY KEY, legal_name TEXT, industry TEXT, region TEXT, incorporation_year INTEGER
);
CREATE TABLE accounts (
 company_number TEXT NOT NULL REFERENCES companies(company_number), fiscal_year INTEGER NOT NULL,
 period_end TEXT NOT NULL, total_assets REAL, turnover REAL, profit REAL, equity REAL, employees REAL,
 PRIMARY KEY(company_number, fiscal_year)
);
CREATE VIEW growth AS
WITH pairs AS (
 SELECT *, LEAD(fiscal_year) OVER w AS next_year,
 LEAD(total_assets) OVER w AS next_assets,
 LEAD(period_end) OVER w AS next_end
 FROM accounts WINDOW w AS (PARTITION BY company_number ORDER BY fiscal_year)
)
SELECT company_number, fiscal_year, next_year, total_assets, next_assets,
 100.0*(next_assets-total_assets)/total_assets AS growth_pct
FROM pairs WHERE next_year=fiscal_year+1 AND total_assets>0 AND next_assets>=0
 AND julianday(next_end)-julianday(period_end) BETWEEN 330 AND 400;
