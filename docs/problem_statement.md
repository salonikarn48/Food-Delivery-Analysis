# Problem Statement and KPI Definitions: Food Delivery Analysis

## 1\. Background

Online food delivery platforms compete on delivery speed and restaurant quality. Slow deliveries and poorly rated restaurants lead to lost customers, so the business needs to know which restaurants perform well and where delivery is slow.

## 2\. Problem Statement

Using Swiggy restaurant listing data from 9 Indian cities, find out:

1. What is the average delivery time and average rating for each restaurant?
2. Which are the top 10 restaurants?
3. Where and for which kinds of restaurants is delivery slowest?

## 3\. Dataset

|Item|Detail|
|-|-|
|Source|Swiggy restaurant dataset (`swiggy.csv`)|
|Grain|One row per restaurant outlet listing (not per customer order)|
|Raw size|8,680 rows, 10 columns|
|Cities|Kolkata, Mumbai, Chennai, Pune, Hyderabad, Bangalore, Ahmedabad, Delhi, Surat|
|Columns|ID, Area, City, Restaurant, Price, Avg ratings, Total ratings, Food type, Address, Delivery time|

**Limitations**

* Delivery time is one estimated value per outlet, not measured per order.
* The dataset has no traffic, weather or distance columns, so it shows *where* delays happen but cannot prove *why*.
* `Total ratings` is bucketed (20, 50, 80, 100, 500, 1000, 5000, 10000), not an exact count.

## 4\. KPI Definitions

|KPI|Definition|Level|
|-|-|-|
|Average delivery time|Mean of `delivery\_time\_min` (minutes)|Restaurant, city, area, cuisine, price band|
|Average rating|Mean of `avg\_rating` (2.0 to 5.0)|Restaurant, city, area, cuisine|
|Late delivery %|Share of outlets with delivery time **over 60 minutes**|City, area, cuisine, price band|
|Outlet count|Number of outlets|Restaurant, city|
|Top 10 restaurants|Outlets with **at least 500 ratings**, ranked by highest rating, then faster delivery, then more ratings|Outlet|

**Notes on the definitions**

* The 60-minute "late" threshold is our own choice because the data has no promised delivery time.
* Restaurant-level averages are the mean across all outlets of the same restaurant name.
* The 500-rating minimum stops outlets with very few ratings from ranking at the top.

## 5\. Scope of the Deliverables

Python cleaning script, data-quality report, star-schema diagram, Oracle SQL scripts (DDL, load, queries, views), Power BI dashboard with slicers and drill-down, insights summary, README, GitHub repository and demo video.

## 6\. Success Criteria

* Average delivery time and rating per restaurant are correct. Five sample restaurants are verified in both Oracle SQL and Power BI.The top 10 restaurants are listed with the ranking rule stated.
* Delay patterns are summarised by city, price band and cuisine.

