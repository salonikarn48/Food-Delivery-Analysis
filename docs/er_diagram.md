# Star Schema: Swiggy Restaurant Delivery

Grain: one row per restaurant outlet listing in `fact_outlet_delivery`.

```mermaid
erDiagram
    DIM_RESTAURANT ||--|| FACT_OUTLET_DELIVERY : "restaurant_key"
    DIM_LOCATION   ||--o{ FACT_OUTLET_DELIVERY : "location_key"
    DIM_PRICE_BAND ||--o{ FACT_OUTLET_DELIVERY : "price_band_key"

    FACT_OUTLET_DELIVERY {
        number restaurant_key PK, FK
        number location_key FK
        number price_band_key FK
        number price
        number avg_rating
        number total_ratings
        number delivery_time_min
        number is_late
        number is_outlier
    }
    DIM_RESTAURANT {
        number restaurant_key PK
        varchar restaurant_name
        varchar address
        varchar food_type
        varchar primary_cuisine
    }
    DIM_LOCATION {
        number location_key PK
        varchar city
        varchar area
    }
    DIM_PRICE_BAND {
        number price_band_key PK
        varchar band_name
        number min_price
        number max_price
    }
```

Pipeline: `swiggy.csv` -> `clean_swiggy.py` -> `swiggy_clean.csv` -> `STG_SWIGGY` -> dimensions + fact -> views -> Power BI.
