---SILVER LAYER------------
DROP TABLE IF EXISTS silver.customer_info;
CREATE TABLE silver.customer_info(
            customer_id VARCHAR(50),
			customer_unique_id VARCHAR(50),
			customer_zip_code_prefix VARCHAR(10),
			customer_city VARCHAR(50),
			customer_state VARCHAR(2)
    );
DROP TABLE IF EXISTS silver.geoloc_info;
CREATE TABLE silver.geoloc_info(
            geolocation_zip_code_prefix VARCHAR(50),
			geolocation_lat  NUMERIC(10,8),
			geolocation_lng  NUMERIC(11,8),
			geolocation_city VARCHAR(50),
			geolocation_state VARCHAR(2)
);
DROP TABLE IF EXISTS silver.order_items;
CREATE TABLE silver.order_items(
            order_id VARCHAR(50),
			order_item_id INT,
			product_id  VARCHAR(50),
			seller_id  VARCHAR(50),
			shipping_limit_date TIMESTAMP,
			price NUMERIC(10,2),
			freight_value NUMERIC(10,2)
)
DROP TABLE IF EXISTS silver.order_pay;
CREATE TABLE silver.order_pay(
				order_id   VARCHAR(50),
				payment_sequential INT,
				payment_type VARCHAR(50),
				payment_installments INT,
				payment_value NUMERIC(10,2)
)
DROP TABLE IF EXISTS silver.order_rev;
CREATE TABLE silver.order_rev(
			review_id  VARCHAR(50),
			order_id   VARCHAR(50),
			review_score INT,
			review_comment_title TEXT,
			review_comment_message TEXT,
			review_creation_date TIMESTAMP,
			review_answer_timestamp TIMESTAMP
)
DROP TABLE IF EXISTS silver.orders_info;
CREATE TABLE silver.orders_info(
					order_id  VARCHAR(50),
					customer_id VARCHAR(50),
					order_status VARCHAR(50),
					order_purchase_timestamp TIMESTAMP,
					order_approved_at TIMESTAMP,
					order_delivered_carrier_date TIMESTAMP,
					order_delivered_customer_date TIMESTAMP,
					order_estimated_delivery_date TIMESTAMP
)
DROP TABLE IF EXISTS silver.products_info;
CREATE TABLE silver.products_info(
				product_id  VARCHAR(50),
				product_category_name VARCHAR(50),
				product_name_lenght INT,
				product_description_lenght INT,
				product_photos_qty INT,
				product_weight_g INT,
				product_length_cm INT,
				product_height_cm INT,
				product_width_cm INT
)
DROP TABLE IF EXISTS silver.sellers_info;
CREATE TABLE silver.sellers_info(
				seller_id VARCHAR(50), 
				seller_zip_code_prefix VARCHAR(50),
				seller_city VARCHAR(50),
				seller_state VARCHAR(50)
				)
DROP TABLE IF EXISTS silver.product_cat;
CREATE TABLE silver.product_cat(
			product_category_name VARCHAR(50),
			product_category_name_english VARCHAR(50)
			)
----------------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE silver.load_silver()
LANGUAGE plpgsql
AS $$
DECLARE 
        v_start_time TIMESTAMP;
		v_end_time TIMESTAMP;
	
BEGIN
     v_start_time := clock_timestamp();
     RAISE NOTICE '==================================================================';
	 RAISE NOTICE 'Silver table loaded successfully';
	 RAISE NOTICE '==================================================================';

     RAISE NOTICE '-------------------------------------------------------------------';
	 RAISE NOTICE 'Customer table loaded successfully';
	 RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
    RAISE NOTICE 'truncating table>> silver.customer_info';
	TRUNCATE TABLE silver.customer_info;
	RAISE NOTICE 'Inserting data info>> silver.customer_info';
	INSERT INTO silver.customer_info(
			customer_id,
			customer_unique_id,
			customer_zip_code_prefix,
			customer_city ,
			customer_state
			)
	SELECT  customer_id,
			customer_unique_id,
			customer_zip_code_prefix,
			INITCAP(TRIM(customer_city)) customer_city ,
			customer_state
	FROM bronze.customer_info;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in customer_info: %', SQLERRM;
    END;

    RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Geolocation table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
    RAISE NOTICE 'truncating table>> silver.geoloc_info';
	TRUNCATE TABLE silver.geoloc_info;
	RAISE NOTICE 'Inserting date info>> silver.geoloc_info';
	INSERT INTO silver.geoloc_info(
			geolocation_zip_code_prefix,
			geolocation_lat ,
			geolocation_lng,
			geolocation_city,
			geolocation_state 
	)
	SELECT geolocation_zip_code_prefix, 
	geolocation_lat, 
	geolocation_lng,
	INITCAP(TRIM(geolocation_city)) geoloaction_city,
	geolocation_state 
	FROM(
	SELECT *,ROW_NUMBER() OVER(PARTITION BY geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,geolocation_city,
	geolocation_state ORDER BY geolocation_zip_code_prefix) AS unique_val
	FROM bronze.geoloc_info
	)
	WHERE unique_val=1;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in geoloc_info: %', SQLERRM;
	END ;
    RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Order Items table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
	RAISE NOTICE 'truncating table>> silver.order_items';
	TRUNCATE TABLE silver.order_items;
	RAISE NOTICE 'Inserting date info>> silver.order_itmes';
	INSERT INTO silver.order_items(
			order_id, 
			order_item_id, 
			product_id, 
			seller_id,
			shipping_limit_date,
			price ,
			freight_value
	)
	SELECT order_id, order_item_id, product_id, seller_id,shipping_limit_date, price, freight_value FROM bronze.order_items;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in order_items: %', SQLERRM;
	END ;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Order payments table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
	RAISE NOTICE 'truncating table>> silver.order_pay';
	TRUNCATE TABLE silver.order_pay;
	RAISE NOTICE 'inserting data info>> silver.order_pay';
	INSERT INTO silver.order_pay(
			order_id,
			payment_sequential,
			payment_type,
			payment_installments,
			payment_value
	)
	SELECT 
	    order_id,
		payment_sequential,
		REPLACE(payment_type, '_',' ') payment_type,
		payment_installments,
		SUM(payment_value) payment_value
	FROM bronze.order_pay;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in order_pay: %', SQLERRM;
	END ;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Order reviews table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
	BEGIN
	RAISE NOTICE 'truncating table>> silver.order_rev';
	TRUNCATE TABLE silver.order_rev;
	RAISE NOTICE 'inserting data info>> silver.order_rev';
	INSERT INTO silver.order_rev(
	review_id,
	order_id,
	review_score,
	review_comment_title,
	review_comment_message,
	review_creation_date,
	review_answer_timestamp
	)
	SELECT review_id,
	order_id,
	review_score,
	CASE WHEN TRIM(review_comment_title)=' ' THEN NULL
	         ELSE TRIM(review_comment_title)
			 END review_comment_title,
	CASE WHEN TRIM(review_comment_message)=' ' THEN NULL
	         ELSE TRIM(review_comment_message)
			 END review_comment_message,
	CAST(review_creation_date AS DATE) review_creation_date,
	CAST(review_answer_timestamp AS DATE) review_answer_timestamp
	FROM bronze.order_rev;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in order_rev: %', SQLERRM;
	END ;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Orders table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
	RAISE NOTICE 'truncating table>> silver.orders_info';
	TRUNCATE TABLE silver.orders_info;
	RAISE NOTICE 'inserting data info>> silver.orders_info';
	INSERT INTO silver.orders_info(
			order_id,
			customer_id,
			order_status,
			order_purchase_timestamp,
			order_approved_at,
			order_delivered_carrier_date,
			order_delivered_customer_date,
			order_estimated_delivery_date
	)
	SELECT 
	        order_id,
			customer_id,
			order_status,
	CASE WHEN order_purchase_timestamp>order_approved_at THEN NULL
	ELSE order_purchase_timestamp
	END,
	CASE WHEN order_approved_at>order_delivered_carrier_date THEN NULL
	ELSE order_approved_at
	END,
	CASE WHEN order_delivered_carrier_date>order_delivered_customer_date THEN NULL
	ELSE order_delivered_carrier_date
	END,
	order_delivered_customer_date,
	order_estimated_delivery_date
	FROM bronze.orders_info;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in orders_info: %', SQLERRM;
	END ;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'products table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
	BEGIN
	RAISE NOTICE 'truncating table>> silver.products_info';
	TRUNCATE TABLE silver.products_info;
	RAISE NOTICE 'inserting data info>> silver.products_info';
	INSERT INTO silver.products_info(
			product_id,
			product_category_name ,
			product_name_lenght,
			product_description_lenght,
			product_photos_qty,
			product_weight_g ,
			product_length_cm,
			product_height_cm,
			product_width_cm
	)
	SELECT 
	        product_id,
			CASE WHEN REPLACE(INITCAP(product_category_name),'_',' ')IS NULL THEN 'N/A'
		    ELSE REPLACE(INITCAP(product_category_name),'_',' ')
		    END ,
			product_name_lenght,
			product_description_lenght,
			product_photos_qty,
			CASE WHEN product_weight_g =0 THEN NULL
			ELSE product_weight_g
			END,
			product_length_cm,
			product_height_cm,
			product_width_cm
	FROM bronze.products_info;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in products_info: %', SQLERRM;
	END;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'sellers table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
    BEGIN
	RAISE NOTICE 'truncating table>> silver.sellers_info';
	TRUNCATE TABLE silver.sellers_info;
	RAISE NOTICE 'inserting data info>> silver.sellers_info';
	INSERT INTO silver.sellers_info(
				seller_id,
				seller_zip_code_prefix,
				seller_city ,
				seller_state
	)
	SELECT 
		seller_id,
		seller_zip_code_prefix,
		INITCAP(seller_city ),
		seller_state
		FROM bronze.sellers_info;
		EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in sellers_info: %', SQLERRM;
	END;
	RAISE NOTICE '-------------------------------------------------------------------';
	RAISE NOTICE 'Producsts category table loaded successfully';
	RAISE NOTICE '-------------------------------------------------------------------';
	BEGIN
	RAISE NOTICE 'truncating table>> silver.product_cat';
	TRUNCATE TABLE silver.product_cat;
	RAISE NOTICE 'inserting data info>> silver.product_cat';
	INSERT INTO silver.product_cat(
				product_category_name,
				product_category_name_english
	)
	SELECT 
	REPLACE(INITCAP(product_category_name),'_',' ') product_category_name,
	REPLACE(INITCAP(product_category_name_english),'_',' ') product_category_name_english
	FROM bronze.product_cat;
	EXCEPTION 
	         WHEN OTHERS THEN
			          RAISE NOTICE 'Error in product_cat: %', SQLERRM;
	END ;
	v_end_time := clock_timestamp();
	RAISE NOTICE'====================================================================';
	RAISE NOTICE'Silver load completed';
	RAISE NOTICE'End Time:%', v_end_time;
	RAISE NOTICE'Total Duration: %', v_end_time-v_start_time;
	RAISE NOTICE'=====================================================================';
END ;
$$;
CALL silver.load_silver();
	
SELECT * FROM silver.order_pay

SELECT * FROM silver.product_cat;
SELECT * FROM silver.customer_info;
SELECT* FROM silver.geoloc_info;
SELECT * FROM silver.order_items;
SELECT * FROM silver.order_rev;
SELECT * FROM silver.orders_info;
SELECT * FROM silver.products_info;
SELECT * FROM silver.sellers_info;













