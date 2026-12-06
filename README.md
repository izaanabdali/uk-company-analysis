# UK Company Financial Analysis
A SQL-first, AI-assisted portfolio project using the Fliar Research public-filings sample. No API key or ML required.

## Run in VS Code
1. Copy `sample.csv` from the previous UK company intelligence project into this folder (or download the original sample from https://github.com/Busineessfree/uk-company-financials-2019-2025).
2. `python -m pip install -r requirements.txt`
3. Open `analysis.ipynb`, select your Python kernel, then Run All.

The six questions cover industry, region, age, size, consistent growth and missingness. SQL uses joins, CTEs, window functions and aggregates. Raw data is not included; review upstream licensing and do not republish the CSV. Results are generated on execution. The earlier financial pipeline processed 99,844 company-year records from 51,433 companies; the new notebook applies additional period checks to growth comparisons, so counts may differ.

## Limitations
Asset growth is not profit or revenue growth. Descriptive comparisons are not causal. Industry and region are snapshot classifications. This notebook is AI-assisted and should be independently reviewed and extended before presentation.
