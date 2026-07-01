CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;

DROP TABLE IF EXISTS bronze.customer_info;
CREATE TABLE bronze.customer_info(
            customer_id VARCHAR(50),
			customer_unique_id VARCHAR(50),
			customer_zip_code_prefix VARCHAR(10),
			customer_city VARCHAR(50),
			customer_state VARCHAR(2)
    );
DROP TABLE IF EXISTS bronze.geoloc_info;
CREATE TABLE bronze.geoloc_info(
            geolocation_zip_code_prefix VARCHAR(50),
			geolocation_lat  NUMERIC(10,8),
			geolocation_lng  NUMERIC(11,8),
			geolocation_city VARCHAR(50),
			geolocation_state VARCHAR(2)
);
DROP TABLE IF EXISTS bronze.order_items;
CREATE TABLE bronze.order_items(
            order_id VARCHAR(50),
			order_item_id INT,
			product_id  VARCHAR(50),
			seller_id  VARCHAR(50),
			shipping_limit_date TIMESTAMP,
			price NUMERIC(10,2),
			freight_value NUMERIC(10,2)
)
DROP TABLE IF EXISTS bronze.order_pay;
CREATE TABLE bronze.order_pay(
				order_id   VARCHAR(50),
				payment_sequential INT,
				payment_type VARCHAR(50),
				payment_installments INT,
				payment_value NUMERIC(10,2)
)
DROP TABLE IF EXISTS bronze.order_rev;
CREATE TABLE bronze.order_rev(
			review_id  VARCHAR(50),
			order_id   VARCHAR(50),
			review_score INT,
			review_comment_title TEXT,
			review_comment_message TEXT,
			review_creation_date TIMESTAMP,
			review_answer_timestamp TIMESTAMP
)
DROP TABLE IF EXISTS bronze.orders_info;
CREATE TABLE bronze.orders_info(
					order_id  VARCHAR(50),
					customer_id VARCHAR(50),
					order_status VARCHAR(50),
					order_purchase_timestamp TIMESTAMP,
					order_approved_at TIMESTAMP,
					order_delivered_carrier_date TIMESTAMP,
					order_delivered_customer_date TIMESTAMP,
					order_estimated_delivery_date TIMESTAMP
)
DROP TABLE IF EXISTS bronze.products_info;
CREATE TABLE bronze.products_info(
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
DROP TABLE IF EXISTS bronze.sellers_info;
CREATE TABLE bronze.sellers_info(
				seller_id VARCHAR(50), 
				seller_zip_code_prefix VARCHAR(50),
				seller_city VARCHAR(50),
				seller_state VARCHAR(50)
				)
DROP TABLE IF EXISTS bronze.product_cat;
CREATE TABLE bronze.product_cat(
product_category_name VARCHAR(50),
product_category_name_english VARCHAR(50)
)
-----------STORED PROCEDURE-----------------------
CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
DECLARE
        v_start_time TIMESTAMP;
	    v_end_time TIMESTAMP;
BEGIN
	     v_start_time:= clock_timestamp();
	
		 RAISE NOTICE '===============================================================';
		 RAISE NOTICE 'BRONZE TBALE LOADED SUCCESSFULLY';
		 RAISE NOTICE '===============================================================';
	-------------------------------------------------------------------------------------------------------------------------
	-------------------------------------------------------------------------------------------------------------------------
	
		 RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'customer bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.customer_table';
		 TRUNCATE TABLE bronze.customer_info;
	
		 RAISE NOTICE '>> Inserting table into: bronze.customer_info';
		 COPY bronze.customer_info FROM
		 'C:\Users\sajja\Downloads\archive\olist_customers_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in customer_info: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
		RAISE NOTICE '---------------------------------------------------------------';
		RAISE NOTICE 'geo_location bronze table loaded successfully';
		RAISE NOTICE '---------------------------------------------------------------';
	
	    BEGIN
	    RAISE NOTICE '>> Truncating table: bronze.geoloc_table';
		TRUNCATE TABLE bronze.geoloc_info;
	
		RAISE NOTICE '>> Inserting table into: bronze.geoloc_info';
		COPY bronze.geoloc_info FROM
	    'C:\Users\sajja\Downloads\archive\olist_geolocation_dataset.csv'
		DELIMITER ','
		CSV HEADER;
	    EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in geoloc_info: %', SQLERRM;
	    END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------		
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'order_item bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.orderitems_table';
		 TRUNCATE TABLE bronze.order_items;
	
		 RAISE NOTICE '>> Inserting table into: bronze.order_items';
		 COPY bronze.order_items FROM
		'C:\Users\sajja\Downloads\archive\olist_order_items_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in order_items: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'order_payments bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.orderpay_table';
		 TRUNCATE TABLE bronze.order_pay;
	
		 RAISE NOTICE '>> Inserting table into: bronze.order_pay';
		 COPY bronze.order_pay FROM
		'C:\Users\sajja\Downloads\archive\olist_order_payments_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in order_pay: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'order_reviews bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
         BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.orderrev_table';
		 TRUNCATE TABLE bronze.order_rev;
	
		 RAISE NOTICE '>> Inserting table into: bronze.order_rev';
		 COPY bronze.order_rev FROM
		'C:\Users\sajja\Downloads\archive\olist_order_reviews_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in order_rev: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'orders bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.orders_table';
		 TRUNCATE TABLE bronze.orders_info;
	
		 RAISE NOTICE '>> Inserting table into: bronze.orders_info';
		 COPY bronze.orders_info FROM
		 'C:\Users\sajja\Downloads\archive\olist_orders_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
		 EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in orders_info: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'products bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.products_table';
		 TRUNCATE TABLE bronze.products_info;
	
		 RAISE NOTICE '>> Inserting table into: bronze.products_info';
		 COPY bronze.products_info FROM
		'C:\Users\sajja\Downloads\archive\olist_products_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in products_info: %', SQLERRM;
		 END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'sellers bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.sellers_table';
		 TRUNCATE TABLE bronze.sellers_info;
	
		 RAISE NOTICE '>> Inserting table into: bronze.sellers_info';
	     COPY bronze.sellers_info FROM
		 'C:\Users\sajja\Downloads\archive\olist_sellers_dataset.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in sellers_info: %', SQLERRM;
		  END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	
	     RAISE NOTICE '---------------------------------------------------------------';
		 RAISE NOTICE 'product_category bronze table loaded successfully';
		 RAISE NOTICE '---------------------------------------------------------------';
	
	     BEGIN
	     RAISE NOTICE '>> Truncating table: bronze.productcat_table';
		 TRUNCATE TABLE bronze.product_cat;
	
		 RAISE NOTICE '>> Inserting table into: bronze.product_cat';
	     COPY bronze.product_cat FROM
		'C:\Users\sajja\Downloads\archive\product_category_name_translation.csv'
		 DELIMITER ','
		 CSV HEADER;
	     EXCEPTION
			         WHEN OTHERS THEN
					 RAISE NOTICE 'Error in product_cat: %', SQLERRM;
			END;
	---------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------------------------------------------
	    v_end_time := clock_timestamp();
		RAISE NOTICE'=======================================================================';
		RAISE NOTICE'Bronze Load Completed';
		RAISE NOTICE'End Time: %',v_end_time;
		RAISE NOTICE'Total Duration: %', v_end_time - v_start_time;
		RAISE NOTICE'=======================================================================';
END;
$$;
CALL bronze.load_bronze();
SELECT * FROM bronze.orders_info;
SELECT * FROM bronze.products_info;
SELECT * FROM bronze.sellers_info;
SELECT * FROM bronze.geoloc_info;
SELECT * FROM bronze.order_items;
SELECT * FROM bronze.order_pay;
SELECT * FROM bronze.order_rev;
SELECT * FROM bronze.product_cat;
SELECT * FROM bronze.customer_info;
TRUNCATE TABLE bronze.customer_info;