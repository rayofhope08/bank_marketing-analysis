# bank_marketing-analysis
# Bank Marketing Campaign Conversion Analysis

Diagnostic SQL (PostgreSQL) and interactive 2-page HTML dashboard examining term-deposit conversion drivers, repeat-call fatigue, and channel/timing efficiency on the UCI Bank Marketing dataset.

## Headline Metrics
- **Full-dataset baseline (`bank-additional-full.csv`):** 41,188 contacts · 4,640 conversions · **11.27%**
- **Verified sample breakdown (`bank-additional.csv`):** 4,119 contacts · 451 conversions · **10.95%**
- **Data hygiene rules:** Call `duration` excluded to prevent post-outcome leakage; missing values audited as `'unknown'` (0 real `NULL`s in key fields).

## Dashboard Preview
![Page 1 — Overview & Client Segments](assets/dashboard_page1.bankmarketing.png)
![Page 2 — Campaign Fatigue, Channel & Timing](assets/dashboard_page2.bankmarketing.png)

## Repo Contents
- `sql/bank_marketing_2.sql` — Cleaned PostgreSQL setup, hygiene checks, segmentation, fatigue, and channel/month queries.
- `bank_marketing_dashboard.html` — Offline-capable 2-page interactive report (includes Print / Save PDF).
- `Bank_Marketing_Case_Study.docx` — Full 9-section case study with experiment designs and caveats.
- `Bank_Marketing_2_SQL_Explained.docx` — Plain-English walkthrough of every query in `bank_marketing_2.sql`.
- `data/` — Aggregated summary CSV exports (raw dataset not redistributed).

## Data Source & License
Moro, Rita & Cortez (2014), UCI Machine Learning Repository (**CC BY 4.0**). Raw data files are not included in this repository.
