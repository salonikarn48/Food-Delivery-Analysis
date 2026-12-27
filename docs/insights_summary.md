# Swiggy Food Delivery Analysis — Insights Summary

## Executive Overview & Scope

This summary reports observed patterns from the cleaned Swiggy restaurant outlet dataset ([`clean/swiggy_clean.csv`](../clean/swiggy_clean.csv)), derived from [`raw/swiggy.csv`](../raw/swiggy.csv).

- **Dataset size:** **8,680** raw outlet listings → **8,677** clean outlet listings (**3** duplicate records removed) across **9** cities, **842** city–area combinations, and **7,865** distinct restaurant names.
- **Overall delivery performance:** Mean delivery time is **53.97 min** (range **20–109 min**), with **2,682** outlets (**30.91%**) classified as **late** (`delivery_time_min > 60`, matching the `is_late` KPI).
- **Ratings:** Mean outlet rating across all listings is **3.66**.

> **Important Analytical Caveat:** This dataset captures static restaurant listing attributes (city, area, price, ratings, cuisines, and quoted delivery time). It contains **no traffic, weather, distance, rider-availability, or order-timestamp columns**. All findings below describe **observed patterns in the listing data, not proven causes**.

---

## 1. Late Deliveries by City

Delivery times and late rates (`> 60 min`) vary sharply across the 9 cities:

| City | Outlets | Avg Delivery (min) | Late Outlets (>60 min) | Late % | Avg Rating |
|---|---:|---:|---:|---:|---:|
| Kolkata | 1,346 | 67.8 | 942 | 70.0% | 3.70 |
| Chennai | 1,106 | 59.0 | 513 | 46.4% | 3.78 |
| Pune | 1,090 | 55.9 | 440 | 40.4% | 3.55 |
| Delhi | 611 | 50.7 | 142 | 23.2% | 3.53 |
| Bangalore | 946 | 50.5 | 127 | 13.4% | 3.76 |
| Hyderabad | 1,075 | 49.9 | 323 | 30.0% | 3.70 |
| Surat | 511 | 48.5 | 84 | 16.4% | 3.58 |
| Mumbai | 1,276 | 48.3 | 66 | 5.2% | 3.60 |
| Ahmedabad | 716 | 44.7 | 45 | 6.3% | 3.60 |

**Key patterns:**
- **Kolkata stands out as the slowest market:** **70.0%** of its **1,346** outlets exceed 60 minutes (averaging **67.8 min**), accounting for **942** of the **2,682** late outlets dataset-wide (**35.1%** of all late listings).
- **Chennai (46.4% late)** and **Pune (40.4% late)** also sit well above the overall **30.91%** late rate.
- **Mumbai (5.2% late, 48.3 min)** and **Ahmedabad (6.3% late, 44.7 min)** show the lowest late shares, despite Mumbai having the second-largest outlet count (**1,276**).
- **Hyderabad (30.0% late)** has a moderate mean delivery time (**49.9 min**) alongside a relatively high late share compared with **Bangalore (13.4% late, 50.5 min)**, indicating a wider right tail of >60-minute listings in Hyderabad.

---

## 2. Top 10 Slowest Areas (10+ Outlets)

Filtering to city–area pairs with at least **10** outlets (`HAVING COUNT(*) >= 10` in [`sql/03_queries.sql`](../sql/03_queries.sql)):

| Rank | City | Area | Outlets | Avg Delivery (min) | Late % | Avg Rating |
|---:|---|---|---:|---:|---:|---:|
| 1 | Kolkata | Tollygunge | 10 | 90.7 | 100.0% | 3.48 |
| 2 | Kolkata | Behala | 16 | 89.8 | 100.0% | 3.66 |
| 3 | Kolkata | Baguihati | 10 | 88.4 | 100.0% | 3.63 |
| 4 | Kolkata | Jodhpur Park | 16 | 85.9 | 100.0% | 3.82 |
| 5 | Kolkata | Jadavpur | 31 | 84.6 | 100.0% | 3.24 |
| 6 | Kolkata | Kestopur | 14 | 83.4 | 100.0% | 3.32 |
| 7 | Kolkata | New Alipore | 17 | 83.1 | 100.0% | 3.83 |
| 8 | Kolkata | Alipore | 26 | 81.1 | 100.0% | 3.15 |
| 9 | Kolkata | Dum Dum | 18 | 81.1 | 100.0% | 3.94 |
| 10 | Kolkata | Dumdum | 31 | 79.8 | 100.0% | 3.29 |

**Key patterns:**
- All **10** slowest areas with 10+ outlets are located in **Kolkata**, and every single outlet across these 10 areas (**189** listings total) exceeds **60 minutes** (**100.0% late**).
- **Tollygunge (90.7 min)** and **Behala (89.8 min)** average roughly 45 minutes slower than the fastest city overall (Ahmedabad at **44.7 min**).

---

## 3. Late Deliveries by Primary Cuisine (50+ Outlets)

Primary cuisine is extracted as the first tag in `food_type` (matching `TRIM(REGEXP_SUBSTR(food_type, '[^,]+', 1, 1))` in [`sql/02_load.sql`](../sql/02_load.sql)). **25** primary cuisines have **50+** outlets:

| Primary Cuisine | Outlets | Avg Delivery (min) | Late Outlets | Late % | Avg Rating |
|---|---:|---:|---:|---:|---:|
| Bengali | 71 | 63.4 | 40 | 56.3% | 3.78 |
| Asian | 57 | 59.7 | 28 | 49.1% | 3.94 |
| Continental | 187 | 59.1 | 88 | 47.1% | 3.67 |
| Chinese | 991 | 57.0 | 378 | 38.1% | 3.50 |
| Indian | 1,013 | 55.7 | 375 | 37.0% | 3.54 |
| Italian | 189 | 55.6 | 63 | 33.3% | 3.68 |
| Biryani | 424 | 54.4 | 136 | 32.1% | 3.62 |
| Bakery | 254 | 53.5 | 80 | 31.5% | 3.58 |
| Fast Food | 605 | 53.4 | 175 | 28.9% | 3.53 |
| American | 134 | 53.3 | 37 | 27.6% | 3.91 |
| Mughlai | 89 | 53.2 | 27 | 30.3% | 3.90 |
| Healthy Food | 73 | 53.2 | 21 | 28.8% | 4.02 |
| Arabian | 81 | 53.0 | 28 | 34.6% | 3.68 |
| Pizzas | 272 | 52.8 | 79 | 29.0% | 3.52 |
| North Indian | 1,109 | 52.7 | 310 | 28.0% | 3.72 |
| Street Food | 85 | 52.6 | 17 | 20.0% | 3.63 |
| Snacks | 187 | 52.5 | 48 | 25.7% | 3.49 |
| Beverages | 296 | 52.4 | 83 | 28.0% | 3.52 |
| South Indian | 465 | 52.2 | 124 | 26.7% | 3.87 |
| Chaat | 55 | 51.3 | 9 | 16.4% | 3.66 |
| Maharashtrian | 51 | 50.4 | 11 | 21.6% | 3.77 |
| Sweets | 100 | 50.3 | 24 | 24.0% | 4.02 |
| Punjabi | 74 | 48.2 | 18 | 24.3% | 3.60 |
| Desserts | 336 | 47.8 | 55 | 16.4% | 3.76 |
| Ice Cream | 220 | 46.0 | 32 | 14.5% | 3.88 |

**Key patterns:**
- **Bengali** (**63.4 min**, **56.3% late**), **Asian** (**59.7 min**, **49.1% late**), and **Continental** (**59.1 min**, **47.1% late**) have the highest average delivery times and late rates. Note that regional cuisine concentration (for example, Bengali outlets in Kolkata) can overlap with city-level delivery patterns.
- **Ice Cream** (**46.0 min**, **14.5% late**) and **Desserts** (**47.8 min**, **16.4% late**) are the fastest categories on average, followed by **Punjabi** (**48.2 min**) and **Sweets** (**50.3 min**).

---

## 4. Late Deliveries by Price Band

| Price Band | Outlets | Avg Delivery (min) | Late Outlets | Late % | Avg Rating |
|---|---:|---:|---:|---:|---:|
| Budget (<=200) | 2,750 | 53.2 | 811 | 29.5% | 3.60 |
| Mid (201-400) | 4,135 | 53.8 | 1,258 | 30.4% | 3.63 |
| Premium (401-800) | 1,369 | 54.4 | 422 | 30.8% | 3.75 |
| Luxury (800+) | 418 | 58.9 | 190 | 45.5% | 3.90 |
| Unknown (`price` null) | 5 | 48.2 | 1 | 20.0% | 3.48 |

**Key patterns:**
- **Budget**, **Mid**, and **Premium** outlets have very similar delivery profiles (**53.2–54.4 min** average, **29.5%–30.8% late**).
- **Luxury (800+)** outlets (**418** listings) stand apart with a noticeably higher average delivery time (**58.9 min**) and late rate (**45.5%**), while also carrying the highest average rating (**3.90**).

---

## 5. Top 10 Outlets (Minimum 500 Ratings)

Ranked by **highest `avg_rating`**, ties broken by **faster `delivery_time_min`**, then **more `total_ratings`** (matching [`sql/03_queries.sql`](../sql/03_queries.sql) Q3 and `vw_top10_outlets` in [`sql/04_views.sql`](../sql/04_views.sql)):

| Rank | Restaurant | Area | City | Avg Rating | Total Ratings | Delivery Time (min) | Price |
|---:|---|---|---|---:|---:|---:|---:|
| 1 | Nic Natural Ice Creams | Hatibagan | Kolkata | 4.8 | 500 | 37 | 120 |
| 2 | Nic Natural Ice Creams | Nanpura | Surat | 4.7 | 500 | 28 | 120 |
| 3 | Corner House Ice Cream | Ashok Nagar | Bangalore | 4.7 | 1,000 | 31 | 250 |
| 4 | Amadora Gourmet Ice Creams | Thousand Lights | Chennai | 4.7 | 500 | 36 | 300 |
| 5 | Theobroma | Bandra Area | Mumbai | 4.7 | 500 | 40 | 800 |
| 6 | Mithai | Ballygunge | Kolkata | 4.7 | 1,000 | 50 | 150 |
| 7 | The Brownie Studio | Aminjikarai | Chennai | 4.7 | 500 | 51 | 300 |
| 8 | Milano Ice Cream | Indiranagar | Bangalore | 4.7 | 500 | 51 | 200 |
| 9 | Momo Sa-Khang By Kailash Kitchen | Anna Nagar | Chennai | 4.7 | 500 | 52 | 200 |
| 10 | The Grand Sweets And Snacks - Amirtham Restaurant | T. Nagar | Chennai | 4.7 | 500 | 58 | 400 |

**Key patterns:**
- **Desserts, ice cream, bakery, and sweets** dominate the highest-rated high-volume outlets (**9 of the top 10**), reinforcing the broader pattern that Ice Cream and Desserts combine strong ratings with shorter delivery times.
- None of the top 10 outlets exceed the 60-minute late threshold (delivery times range from **28 to 58 min**).

---

## 6. Data-Quality Limitations

- **Unstandardized area spelling (`Dum Dum` vs. `Dumdum`):** In Kolkata, `Dum Dum` (**18** outlets, **81.1 min** avg, **3.94** avg rating) and `Dumdum` (**31** outlets, **79.8 min** avg, **3.29** avg rating) appear as separate `area` strings in the source data. Because `clean_swiggy.py` only strips leading/trailing whitespace and does not normalize internal casing/spacing variants, both appear separately in `dim_location` and in the Top 10 Slowest Areas table above. Merging them would yield a single 49-outlet area rather than two separate entries.
- **Missing prices (`Unknown` band):** **5** outlets had `price = 0` in the raw CSV and were converted to null (`Unknown` price band) rather than dropped so their valid rating and delivery-time records are retained.
- **Delivery-time outliers:** **22** listings exceed the IQR upper fence (`delivery_time_min > 94`, spanning **95–109 min**); they are flagged with `delivery_outlier = True` / `is_outlier = 1` and kept in the dataset.
- **No operational context columns:** As noted above, the absence of traffic, weather, order timestamp, prep time, and delivery distance fields prevents attributing observed city, area, cuisine, or price-band delays to specific root causes.
