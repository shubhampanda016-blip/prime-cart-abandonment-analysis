# prime-cart-abandonment-analysis
I analysed 980 e-commerce shopping sessions from October 2025 to find where customers drop off in the purchase funnel and how much cart value is lost at each stage. The work covered data cleaning in Excel, funnel analysis in SQL Server and an interactive Power BI dashboard.
# Prime Cart Sessions & Abandonment Analysis

Analysis of 980 e-commerce cart sessions (Oct 2025) to find where customers
drop off in the purchase funnel and how much cart value is lost at each stage.

## Tools
Excel (data cleaning) · SQL Server (staging + analysis) · Power BI (dashboard)

## What's inside
- `data/` – cleaned dataset (nulls replaced with 0 / Unknown)
- `sql/` – staging, type conversion and funnel analysis queries
- `powerbi/` – interactive dashboard (.pbix) and screenshot

## Key findings
- Only 33.8% of sessions ended in a purchase
- Product Page was the largest single drop-off point (22.1% of sessions)
- Cart stage had the most abandoned value among non-purchase stages

![Dashboard](powerbi/dashboard.png)
