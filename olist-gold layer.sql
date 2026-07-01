DROP VIEW IF EXISTS gold.dim_customers;
CREATE VIEW  gold.dim_customers AS
SELECT 
ROW_NUMBER() OVER(ORDER BY customer_id) AS customer_key,
customer_id,
customer_unique_id,
customer_zip_code_prefix,
customer_city,
customer_state
FROM silver.customer_info 
---------------------------------------------------------------------------------------------------
DROP VIEW IF EXISTS gold.dim_sellers;
CREATE VIEW  gold.dim_sellers AS
SELECT 
ROW_NUMBER() OVER(ORDER BY seller_id) seller_key,
seller_id,
seller_zip_code_prefix,
seller_state
FROM silver.sellers_info;
---------------------------------------------------------------------------------------------------
DROP VIEW IF EXISTS gold.dim_geoloc;
CREATE VIEW  gold.dim_geoloc AS
SELECT 
ROW_NUMBER() OVER(ORDER BY  geolocation_zip_code_prefix) geoloc_key,
geolocation_zip_code_prefix, 
geolocation_lat,
geolocation_lng,
geolocation_city,
geolocation_state
FROM silver.geoloc_info;
--------------------------------------------------------------------------------------------------
DROP VIEW IF EXISTS gold.orders_fact_temp
CREATE VIEW gold.orders_fact_temp AS
SELECT 
ROW_NUMBER() OVER(ORDER BY oi.order_id) order_key,
oi.order_id,  
oi.customer_id, 
ot.product_id, 
ot.seller_id, 
ot.price,
ot.freight_value,
p.payment_type,
p.payment_value,
oi.order_purchase_timestamp,
ot.shipping_limit_date,
oi.order_delivered_customer_date,
oi.order_status,
r.review_score
FROM silver.orders_info oi
LEFT JOIN silver.order_items ot
ON oi.order_id=ot.order_id
LEFT JOIN silver.order_pay p
ON oi.order_id=p.order_id
LEFT JOIN silver.order_rev r
ON oi.order_id=r.order_id
-------------------------------------------------------------------------------------------------------------
CREATE VIEW gold.fact_orders AS
SELECT 
ft.order_key,  
dc.customer_key, 
dp.product_key, 
ds.seller_key, 
ft.price,
ft.freight_value,
ft.payment_type,
ft.payment_value,
ft.order_purchase_timestamp,
ft.shipping_limit_date,
ft.order_delivered_customer_date,
ft.order_status,
ft.review_score
FROM gold.orders_fact_temp ft
LEFT JOIN  gold.dim_customers dc
ON dc.customer_id=ft.customer_id
LEFT JOIN gold.dim_products dp
ON dp.product_id=ft.product_id
LEFT JOIN gold.dim_sellers ds
ON ds.seller_id=ft.seller_id
--------------------------------------------------------------------------------------------------------------