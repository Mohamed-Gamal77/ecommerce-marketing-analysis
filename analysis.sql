CREATE TABLE ecommerce_data (
    transaction_id VARCHAR(50),
    customer_id VARCHAR(50),
    product_id VARCHAR(50),
    transaction_date VARCHAR(50),
    units_sold INT,
    discount_applied FLOAT,
    revenue FLOAT,
    clicks INT,
    impressions INT,
    conversion_rate FLOAT,
    category VARCHAR(100),
    region VARCHAR(50),
    ad_ctr FLOAT,
    ad_cpc FLOAT,
    ad_spend FLOAT
);

select * from synthetic_ecommerce_data;

CREATE TABLE ecommerce_data_clean AS
SELECT * FROM synthetic_ecommerce_data;

DESCRIBE ecommerce_data_clean;

SELECT transaction_date
FROM ecommerce_data_clean
LIMIT 10;

ALTER TABLE ecommerce_data_clean
ADD COLUMN transaction_date_fixed DATE;

UPDATE ecommerce_data_clean
SET transaction_date_fixed = STR_TO_DATE(transaction_date, '%Y-%m-%d');

SELECT transaction_date, transaction_date_fixed
FROM ecommerce_data_clean
LIMIT 10;

ALTER TABLE ecommerce_data_clean
DROP COLUMN transaction_date;

ALTER TABLE ecommerce_data_clean
CHANGE transaction_date_fixed transaction_date DATE;

DESCRIBE ecommerce_data_clean;

SELECT 
COUNT(*) AS total_rows,
SUM(Customer_ID IS NULL) AS null_customers,
SUM(Product_ID IS NULL) AS null_products,
SUM(Units_Sold IS NULL) AS null_units,
SUM(Revenue IS NULL) AS null_revenue
FROM ecommerce_data_clean;

SELECT *
FROM ecommerce_data_clean
WHERE Units_Sold <= 0;

SELECT *
FROM ecommerce_data_clean
WHERE Revenue < 0;

ALTER TABLE ecommerce_data_clean
ADD COLUMN ctr_calculated DECIMAL(6,4);

UPDATE ecommerce_data_clean
SET ctr_calculated = clicks / impressions
WHERE impressions > 0;

SELECT COUNT(*)
FROM ecommerce_data_clean
WHERE impressions = 0;

SELECT COUNT(*)
FROM ecommerce_data_clean
WHERE ctr_calculated IS NULL;

ALTER TABLE ecommerce_data_clean
ADD COLUMN cpc_calculated DECIMAL(8,4);

UPDATE ecommerce_data_clean
SET cpc_calculated = ad_spend / clicks
WHERE clicks > 0;

SELECT ad_spend, clicks, cpc_calculated
FROM ecommerce_data_clean
LIMIT 10;

ALTER TABLE ecommerce_data_clean
ADD COLUMN conversion_rate_calculated DECIMAL(6,4);

/*

UPDATE ecommerce_data_clean
SET conversion_rate_calculated = units_sold / clicks
WHERE clicks > 0;

*/

SELECT units_sold, clicks, (units_sold / clicks) AS calc_rate
FROM ecommerce_data_clean
WHERE clicks > 0
AND (units_sold / clicks) > 1
LIMIT 10;

UPDATE ecommerce_data_clean
SET conversion_rate_calculated =
    CASE
        WHEN units_sold / clicks > 1 THEN 1
        ELSE units_sold / clicks
    END
WHERE clicks > 0;

SELECT 
MIN(conversion_rate_calculated),
MAX(conversion_rate_calculated)
FROM ecommerce_data_clean;

ALTER TABLE ecommerce_data_clean
DROP COLUMN conversion_rate;

ALTER TABLE ecommerce_data_clean
ADD COLUMN roas DECIMAL(8,4);

UPDATE ecommerce_data_clean
SET roas = revenue / ad_spend
WHERE clicks > 0;

SELECT
format(COUNT(*),2) AS total_transactions,
format(SUM(units_sold),2) AS total_units_sold,
format(SUM(revenue),2) AS total_revenue,
format(SUM(ad_spend),2) AS total_ad_spend,
AVG(ctr_calculated) AS avg_ctr,
AVG(cpc_calculated) AS avg_cpc,
AVG(roas) AS avg_roas
FROM ecommerce_data_clean;

SELECT
category,
format(SUM(revenue),2) AS total_revenue,
format(SUM(ad_spend),2) AS total_ad_spend,
AVG(roas) AS avg_roas
FROM ecommerce_data_clean
GROUP BY category
ORDER BY total_revenue DESC;

SELECT
region,
SUM(revenue) AS total_revenue,
AVG(roas) AS avg_roas,
AVG(cpc_calculated) AS avg_cpc
FROM ecommerce_data_clean
GROUP BY region
ORDER BY total_revenue DESC;

SELECT
region,
format(SUM(revenue),2) AS total_revenue,
AVG(roas) AS avg_roas,
AVG(cpc_calculated) AS avg_cpc
FROM ecommerce_data_clean
GROUP BY region
ORDER BY total_revenue DESC;

SELECT
YEAR(transaction_date) AS year,
MONTH(transaction_date) AS month,
format(SUM(revenue),2) AS total_revenue
FROM ecommerce_data_clean
GROUP BY year, month
ORDER BY year, month;