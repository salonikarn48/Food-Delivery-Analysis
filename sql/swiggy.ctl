OPTIONS (SKIP=1)
LOAD DATA
CHARACTERSET UTF8
INFILE 'clean/swiggy_clean.csv'
TRUNCATE
INTO TABLE stg_swiggy
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  id, area, city, restaurant, price, avg_rating, total_ratings,
  food_type, address, delivery_time_min, delivery_outlier, price_band, is_late
)
