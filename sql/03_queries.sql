-- 03_queries.sql : Analysis queries

-- Q1. Average delivery time and rating per restaurant (chain level), top 20 by outlet count
SELECT r.restaurant_name,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),2) AS avg_delivery_min,
       ROUND(AVG(f.avg_rating),2)        AS avg_rating
FROM fact_outlet_delivery f
JOIN dim_restaurant r ON r.restaurant_key = f.restaurant_key
GROUP BY r.restaurant_name
ORDER BY outlets DESC, r.restaurant_name
FETCH FIRST 20 ROWS ONLY;

-- Q2. Verification: the 5 restaurants checked in pandas
-- Expected: Subway 38.10/4.28, Baskin Robbins 37.10/4.14, La Pino'Z Pizza 45.15/4.12,
--           Nic Natural Ice Creams 35.90/4.59, Oven Story Pizza 46.89/3.99
SELECT r.restaurant_name,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),2) AS avg_delivery_min,
       ROUND(AVG(f.avg_rating),2)        AS avg_rating
FROM fact_outlet_delivery f
JOIN dim_restaurant r ON r.restaurant_key = f.restaurant_key
WHERE r.restaurant_name IN ('Subway','Baskin Robbins','La Pino''Z Pizza',
                            'Nic Natural Ice Creams','Oven Story Pizza')
GROUP BY r.restaurant_name
ORDER BY r.restaurant_name;

-- Q3. Top 10 outlets: at least 500 ratings, highest rating first,
--     ties broken by faster delivery, then more ratings
SELECT r.restaurant_name, l.area, l.city,
       f.avg_rating, f.total_ratings, f.delivery_time_min
FROM fact_outlet_delivery f
JOIN dim_restaurant r ON r.restaurant_key = f.restaurant_key
JOIN dim_location   l ON l.location_key   = f.location_key
WHERE f.total_ratings >= 500
ORDER BY f.avg_rating DESC, f.delivery_time_min ASC, f.total_ratings DESC
FETCH FIRST 10 ROWS ONLY;

-- Q4. Delay by city (late = over 60 min)
SELECT l.city,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),1) AS avg_delivery_min,
       ROUND(100*AVG(f.is_late),1)       AS late_pct,
       ROUND(AVG(f.avg_rating),2)        AS avg_rating
FROM fact_outlet_delivery f
JOIN dim_location l ON l.location_key = f.location_key
GROUP BY l.city
ORDER BY avg_delivery_min DESC;

-- Q5. Delay by price band
SELECT p.band_name,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),1) AS avg_delivery_min,
       ROUND(100*AVG(f.is_late),1)       AS late_pct
FROM fact_outlet_delivery f
JOIN dim_price_band p ON p.price_band_key = f.price_band_key
GROUP BY p.band_name, p.price_band_key
ORDER BY p.price_band_key;

-- Q6. Delay by primary cuisine (cuisines with 50+ outlets)
SELECT r.primary_cuisine,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),1) AS avg_delivery_min,
       ROUND(100*AVG(f.is_late),1)       AS late_pct
FROM fact_outlet_delivery f
JOIN dim_restaurant r ON r.restaurant_key = f.restaurant_key
GROUP BY r.primary_cuisine
HAVING COUNT(*) >= 50
ORDER BY avg_delivery_min DESC;

-- Q7. Slowest 10 areas (areas with 10+ outlets)
SELECT l.city, l.area,
       COUNT(*)                          AS outlets,
       ROUND(AVG(f.delivery_time_min),1) AS avg_delivery_min
FROM fact_outlet_delivery f
JOIN dim_location l ON l.location_key = f.location_key
GROUP BY l.city, l.area
HAVING COUNT(*) >= 10
ORDER BY avg_delivery_min DESC
FETCH FIRST 10 ROWS ONLY;
