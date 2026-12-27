# Swiggy Food Delivery Analysis

End-to-end data cleaning, Oracle star-schema modeling, SQL analysis, and Power BI reporting project built on Swiggy restaurant outlet listings across 9 Indian cities.

---

## Project Overview

This project turns raw Swiggy restaurant listing data into an analytics-ready star schema and reporting layer to evaluate delivery times, late-delivery rates (`> 60 min`), outlet ratings, and cuisine/price-band patterns:

1. **Python Cleaning (`clean_swiggy.py`):** Standardizes column names, trims text fields, removes duplicate listings/outlets, handles invalid zero prices, flags IQR delivery-time outliers, and engineers `price_band` and `is_late` KPI columns.
2. **Oracle SQL Warehouse (`sql/`):** Loads the cleaned dataset into a staging table, populates a star schema (`dim_location`, `dim_price_band`, `dim_restaurant`, `fact_outlet_delivery`), runs analytical queries, and exposes Power BI views.
3. **Insights & BI (`docs/`, Power BI):** Summarizes key city, area, cuisine, price-band, and top-outlet patterns in [`docs/insights_summary.md`](docs/insights_summary.md) and prepares flat/aggregated views for Power BI dashboards.

---

## Dataset

- **Raw file:** [`raw/swiggy.csv`](raw/swiggy.csv) — **8,680** rows, 10 columns (`ID`, `Area`, `City`, `Restaurant`, `Price`, `Avg ratings`, `Total ratings`, `Food type`, `Address`, `Delivery time`).
- **Cleaned file:** [`clean/swiggy_clean.csv`](clean/swiggy_clean.csv) — **8,677** rows, 13 columns (`id`, `area`, `city`, `restaurant`, `price`, `avg_rating`, `total_ratings`, `food_type`, `address`, `delivery_time_min`, `delivery_outlier`, `price_band`, `is_late`).
- **Coverage:** 9 cities, 842 city–area pairs, 7,865 distinct restaurant names.
- **Schema diagram:** See [`docs/er_diagram.md`](docs/er_diagram.md).

---

## Folder Structure

```text
Food_Delivery_Analysis/
├── clean/
│   └── swiggy_clean.csv
├── docs/
│   ├── data_quality_report.md
│   ├── er_diagram.md
│   ├── insights_summary.md
│   ├── problem_statement.md
│   ├── verification_oracle.png
│   └── verification_powerbi.png
├── powerbi/
│   └── Food_Delivery_Analysis.pbix
├── raw/
│   └── swiggy.csv
├── sql/
│   ├── 01_ddl.sql
│   ├── 02_load.sql
│   ├── 03_queries.sql
│   ├── 04_views.sql
│   ├── 05_verification.sql
│   └── swiggy.ctl
├── clean_swiggy.py
└── README.md```

---

## How to Run the Python Cleaning Script

**Prerequisites:** Python 3 with `pandas` installed (`pip install pandas`).

Run from the project root passing the raw input path and cleaned output path:

```bash
python clean_swiggy.py raw/swiggy.csv clean/swiggy_clean.csv
```

*(Note: running `python clean_swiggy.py` with no arguments defaults to `swiggy.csv` and `swiggy_clean.csv` in the current directory.)*

**What `clean_swiggy.py` does:**
1. Standardizes column names (`avg_ratings` → `avg_rating`, `delivery_time` → `delivery_time_min`, lowercase snake_case).
2. Strips leading/trailing whitespace across `area`, `city`, `restaurant`, `food_type`, and `address`.
3. Checks for missing values across columns.
4. Removes full-row duplicates (ignoring `id`) and duplicate outlets (`restaurant` + `area` + `address`), reducing 8,680 rows to 8,677.
5. Converts `price = 0` (5 rows) to null (`NA`) so rating and delivery metrics are preserved.
6. Flags delivery-time outliers using the upper IQR fence (`delivery_time_min > 94` min; 22 rows flagged as `delivery_outlier = True`).
7. Adds `price_band` (`Budget (<=200)`, `Mid (201-400)`, `Premium (401-800)`, `Luxury (800+)`) and `is_late` (`delivery_time_min > 60`), then prints a data-quality summary to the console.

---

## How to Run the Oracle SQL Scripts in Order

**Prerequisites:** Oracle Database 12c+ (e.g., Oracle XE `XEPDB1`), plus SQL*Plus / SQL Developer and optionally SQL*Loader (`sqlldr`).

1. **Create the staging table and star schema:**
   Run [`sql/01_ddl.sql`](sql/01_ddl.sql) in SQL Developer or SQL*Plus. This drops any existing `VW_%` views and schema tables, then creates `stg_swiggy`, `dim_location`, `dim_price_band`, `dim_restaurant`, `fact_outlet_delivery`, and indexes on `location_key` and `price_band_key`.

2. **Load `clean/swiggy_clean.csv` into `STG_SWIGGY`:**
   Use **either** option:
   - **SQL\*Loader** (from the project root — [`sql/swiggy.ctl`](sql/swiggy.ctl) expects the CSV at `clean/swiggy_clean.csv`):
     ```bash
     sqlldr USERID=user/password@//localhost:1521/XEPDB1 CONTROL=sql/swiggy.ctl LOG=swiggy.log
     ```
   - **SQL Developer:** Right-click `STG_SWIGGY` → *Import Data* → select `clean/swiggy_clean.csv` (header = yes, delimiter = comma, enclosure = `"`).

3. **Populate dimensions and fact table:**
   Run [`sql/02_load.sql`](sql/02_load.sql). This inserts the 5 price-band rows, distinct `(city, area)` locations, restaurant attributes (including `primary_cuisine`), and fact metrics, commits, and runs a row-count check (`8,677` rows expected in `stg_swiggy`, `dim_restaurant`, and `fact_outlet_delivery`).

4. **Run analysis and verification queries:**
   Run [`sql/03_queries.sql`](sql/03_queries.sql) to inspect chain-level delivery/rating averages, verify 5 benchmark chains against pandas, and query top 10 outlets, city/price-band/cuisine delays, and the slowest 10 areas.

5. **Create Power BI views:**
   Run [`sql/04_views.sql`](sql/04_views.sql) to create:
   - `vw_outlet_detail` — flat outlet-level view joining fact and all dimensions
   - `vw_restaurant_summary` — chain-level outlet count, avg delivery, avg rating, and total ratings
   - `vw_city_delay` — city-level KPIs (`outlets`, `avg_delivery_min`, `late_pct`, `avg_rating`)
   - `vw_top10_outlets` — ranked top 10 outlets with `total_ratings >= 500`

---

## Power BI Dashboard

File: `powerbi/Food_Delivery_Analysis.pbix`. Data source: Oracle view `VW_OUTLET_DETAIL`.

**Measures:** `Total Outlets`, `Avg Delivery Time (min)`, `Late Delivery %`, `Avg Rating`, and `Rank Score` (ranks by rating, then faster delivery, then more ratings). The calculated column `Outlet` combines restaurant, area and city.

**Pages**
1. **Overview:** KPI cards, slicers (city, primary cuisine, price band), Top 10 outlets (at least 500 ratings), and delivery time with drill-down from city to area to restaurant.
2. **Delay Analysis:** Late delivery % by city, price band, primary cuisine (50+ outlets) and area (10+ outlets).
3. **Verification:** Five chains compared with `sql/05_verification.sql`.

## Verification (Oracle SQL vs Power BI)

| Restaurant | Avg delivery (min) | Avg rating | Outlets |
|---|---:|---:|---:|
| Baskin Robbins | 37.10 | 4.14 | 10 |
| Behrouz Biryani | 43.11 | 4.18 | 9 |
| La Pino'Z Pizza | 45.15 | 4.12 | 13 |
| Nic Natural Ice Creams | 35.90 | 4.59 | 10 |
| Subway | 38.10 | 4.28 | 10 |