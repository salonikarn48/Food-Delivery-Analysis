-- 04_views.sql : Views for Power BI

-- One flat row per outlet (import this into Power BI; build slicers on city, area, cuisine, price band)
CREATE OR REPLACE VIEW vw_outlet_detail AS
SELECT f.restaurant_key,
       r.restaurant_name,
       r.primary_cuisine,
       r.food_type,
       r.address,
       l.city,
       l.area,
       p.band_name AS price_band,
       f.price,
       f.avg_rating,
       f.total_ratings,
       f.delivery_time_min,
       f.is_late,
       f.is_outlier
FROM fact_outlet_delivery f
JOIN dim_restaurant r ON r.restaurant_key = f.restaurant_key
JOIN dim_location   l ON l.location_key   = f.location_key
JOIN dim_price_band p ON p.price_band_key = f.price_band_key;

-- Restaurant (chain) level summary
CREATE OR REPLACE VIEW vw_restaurant_summary AS
SELECT restaurant_name,
       COUNT(*)                          AS outlets,
       ROUND(AVG(delivery_time_min),2)   AS avg_delivery_min,
       ROUND(AVG(avg_rating),2)          AS avg_rating,
       SUM(total_ratings)                AS total_ratings
FROM vw_outlet_detail
GROUP BY restaurant_name;

-- City level KPIs
CREATE OR REPLACE VIEW vw_city_delay AS
SELECT city,
       COUNT(*)                          AS outlets,
       ROUND(AVG(delivery_time_min),1)   AS avg_delivery_min,
       ROUND(100*AVG(is_late),1)         AS late_pct,
       ROUND(AVG(avg_rating),2)          AS avg_rating
FROM vw_outlet_detail
GROUP BY city;

-- Top 10 outlets with rank
CREATE OR REPLACE VIEW vw_top10_outlets AS
SELECT *
FROM (
  SELECT restaurant_name, area, city, avg_rating, total_ratings, delivery_time_min,
         ROW_NUMBER() OVER (ORDER BY avg_rating DESC, delivery_time_min ASC, total_ratings DESC) AS rank_no
  FROM vw_outlet_detail
  WHERE total_ratings >= 500
)
WHERE rank_no <= 10;
