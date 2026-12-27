-- 01_ddl.sql : Star schema for Swiggy restaurant delivery analysis (Oracle 12c+)
-- Grain: one row per restaurant outlet listing.

-- Re-runnable: drop old objects (ignore errors on first run)
BEGIN
  FOR t IN (SELECT object_name FROM user_objects WHERE object_type = 'VIEW' AND object_name LIKE 'VW\_%' ESCAPE '\') LOOP
    EXECUTE IMMEDIATE 'DROP VIEW ' || t.object_name;
  END LOOP;
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN
            ('FACT_OUTLET_DELIVERY','DIM_RESTAURANT','DIM_LOCATION','DIM_PRICE_BAND','STG_SWIGGY')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

-- Staging table: receives swiggy_clean.csv exactly as it is
CREATE TABLE stg_swiggy (
  id                 NUMBER,
  area               VARCHAR2(100),
  city               VARCHAR2(50),
  restaurant         VARCHAR2(200),
  price              NUMBER(10,2),
  avg_rating         NUMBER(3,1),
  total_ratings      NUMBER,
  food_type          VARCHAR2(300),
  address            VARCHAR2(300),
  delivery_time_min  NUMBER,
  delivery_outlier   VARCHAR2(5),
  price_band         VARCHAR2(30),
  is_late            VARCHAR2(5)
);

-- Dimensions
CREATE TABLE dim_location (
  location_key  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  city          VARCHAR2(50)  NOT NULL,
  area          VARCHAR2(100) NOT NULL,
  CONSTRAINT uq_dim_location UNIQUE (city, area)
);

CREATE TABLE dim_price_band (
  price_band_key  NUMBER PRIMARY KEY,
  band_name       VARCHAR2(30) NOT NULL,
  min_price       NUMBER,
  max_price       NUMBER
);

CREATE TABLE dim_restaurant (
  restaurant_key   NUMBER PRIMARY KEY,          -- source ID of the outlet
  restaurant_name  VARCHAR2(200) NOT NULL,
  address          VARCHAR2(300),
  food_type        VARCHAR2(300),
  primary_cuisine  VARCHAR2(100)
);

-- Fact
CREATE TABLE fact_outlet_delivery (
  restaurant_key     NUMBER NOT NULL,
  location_key       NUMBER NOT NULL,
  price_band_key     NUMBER NOT NULL,
  price              NUMBER(10,2),
  avg_rating         NUMBER(3,1),
  total_ratings      NUMBER,
  delivery_time_min  NUMBER NOT NULL,
  is_late            NUMBER(1) NOT NULL,        -- 1 if delivery_time_min > 60
  is_outlier         NUMBER(1) NOT NULL,        -- 1 if delivery_time_min > 94 (IQR rule)
  CONSTRAINT pk_fact_outlet PRIMARY KEY (restaurant_key),
  CONSTRAINT fk_fact_rest  FOREIGN KEY (restaurant_key) REFERENCES dim_restaurant (restaurant_key),
  CONSTRAINT fk_fact_loc   FOREIGN KEY (location_key)   REFERENCES dim_location (location_key),
  CONSTRAINT fk_fact_price FOREIGN KEY (price_band_key) REFERENCES dim_price_band (price_band_key)
);

CREATE INDEX ix_fact_loc   ON fact_outlet_delivery (location_key);
CREATE INDEX ix_fact_price ON fact_outlet_delivery (price_band_key);
SELECT COUNT(*) FROM stg_swiggy;