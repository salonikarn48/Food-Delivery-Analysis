-- 02_load.sql : Load swiggy_clean.csv into the star schema
--
-- STEP A: load the CSV into STG_SWIGGY using ONE of these:
--   (1) SQL Developer: right-click STG_SWIGGY > Import Data > choose swiggy_clean.csv
--       (header = yes, delimiter = comma, enclosure = ")
--   (2) SQL*Loader from a terminal:
--       sqlldr USERID=user/password@//localhost:1521/XEPDB1 CONTROL=sql/swiggy.ctl LOG=swiggy.log
--
-- STEP B: run everything below.

-- Price bands
INSERT INTO dim_price_band VALUES (1, 'Budget (<=200)',     0,   200);
INSERT INTO dim_price_band VALUES (2, 'Mid (201-400)',      201, 400);
INSERT INTO dim_price_band VALUES (3, 'Premium (401-800)',  401, 800);
INSERT INTO dim_price_band VALUES (4, 'Luxury (800+)',      801, NULL);
INSERT INTO dim_price_band VALUES (5, 'Unknown',            NULL, NULL);

-- Locations
INSERT INTO dim_location (city, area)
SELECT DISTINCT city, area FROM stg_swiggy;

-- Restaurants (one row per outlet)
INSERT INTO dim_restaurant (restaurant_key, restaurant_name, address, food_type, primary_cuisine)
SELECT id,
       restaurant,
       address,
       food_type,
       TRIM(REGEXP_SUBSTR(food_type, '[^,]+', 1, 1))
FROM stg_swiggy;

-- Fact
INSERT INTO fact_outlet_delivery
SELECT s.id,
       l.location_key,
       CASE WHEN s.price IS NULL    THEN 5
            WHEN s.price <= 200     THEN 1
            WHEN s.price <= 400     THEN 2
            WHEN s.price <= 800     THEN 3
            ELSE 4 END,
       s.price,
       s.avg_rating,
       s.total_ratings,
       s.delivery_time_min,
       CASE WHEN UPPER(s.is_late)          = 'TRUE' THEN 1 ELSE 0 END,
       CASE WHEN UPPER(s.delivery_outlier) = 'TRUE' THEN 1 ELSE 0 END
FROM stg_swiggy s
JOIN dim_location l ON l.city = s.city AND l.area = s.area;

COMMIT;

-- Row-count check: all three should be 8677 (locations will be fewer)
SELECT (SELECT COUNT(*) FROM stg_swiggy)           AS staging_rows,
       (SELECT COUNT(*) FROM dim_restaurant)       AS restaurants,
       (SELECT COUNT(*) FROM fact_outlet_delivery) AS fact_rows,
       (SELECT COUNT(*) FROM dim_location)         AS locations
FROM dual;
