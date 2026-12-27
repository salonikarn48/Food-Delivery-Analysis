SELECT restaurant_name,
       ROUND(AVG(delivery_time_min), 2) AS avg_delivery,
       ROUND(AVG(avg_rating), 2)        AS avg_rating,
       COUNT(*)                         AS outlets
FROM vw_outlet_detail
GROUP BY restaurant_name
ORDER BY outlets DESC, restaurant_name
FETCH FIRST 5 ROWS ONLY;