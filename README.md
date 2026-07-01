# olist-data-warehouse
Built a complete Data Warehouse using the Olist Brazilian E-commerce dataset with PostgreSQL, implementing Bronze, Silver, and Gold layers, ETL processes, and a Star Schema for analytics.
# 🛒 Olist Data Warehouse Project

## 📌 Project Overview

This project demonstrates the design and implementation of a complete Data Warehouse using the **Olist Brazilian E-commerce Dataset** in **PostgreSQL**.

The project follows the **Medallion Architecture** by organizing data into three layers:

* 🥉 Bronze Layer (Raw Data)
* 🥈 Silver Layer (Cleaned & Transformed Data)
* 🥇 Gold Layer (Star Schema for Analytics)

The goal is to transform raw transactional data into an analytics-ready data warehouse suitable for business intelligence and reporting.

---

# 🛠 Technologies Used

* PostgreSQL
* SQL
* ETL Process
* Data Warehouse
* Star Schema
* GitHub

---

# 📂 Project Structure

```
olist-data-warehouse/

│
├── README.md
├── olist-bronze-layer.sql
├── olist-silver-layer.sql
├── olist-gold-layer.sql
└── images/
```

---

# 🥉 Bronze Layer

The Bronze Layer stores the raw data exactly as received from the source dataset.

Tables include:

* customers
* sellers
* products
* geolocation
* orders
* order_items
* order_payments
* order_reviews

No business transformations are performed in this layer.

---

# 🥈 Silver Layer

The Silver Layer focuses on cleaning and preparing the data.

Data quality improvements include:

* Removing duplicates
* Handling NULL values
* Removing unnecessary spaces
* Standardizing text values
* Validating date sequences
* Correcting inconsistent records
* Replacing invalid values where appropriate

This layer creates clean and reliable tables for downstream analysis.

---

# 🥇 Gold Layer

The Gold Layer implements a Star Schema for analytical reporting.

### Dimension Tables

* dim_customers
* dim_products
* dim_sellers

### Fact Table

* fact_orders

The fact table combines:

* Orders
* Order Items
* Payments
* Reviews

Dimension tables provide descriptive business information while the fact table stores measurable business events.

---

# ⭐ Star Schema

The Gold Layer follows a Star Schema where:

* Customer Dimension connects using customer_id
* Product Dimension connects using product_id
* Seller Dimension connects using seller_id
* Fact Orders stores transactional measures

This structure improves analytical query performance and simplifies reporting.

---

# 📊 Measures Included

The fact table includes business metrics such as:

* Price
* Freight Value
* Payment Value
* Review Score
* Purchase Timestamp
* Shipping Date
* Delivery Date
* Order Status

---

# 📈 Skills Demonstrated

* SQL
* PostgreSQL
* ETL Development
* Data Cleaning
* Data Transformation
* Data Validation
* Medallion Architecture
* Data Warehouse Design
* Star Schema Modeling
* Fact & Dimension Modeling
* SQL Joins
* Window Functions

---

# 🚀 Future Improvements

* Add dashboards using Power BI
* Implement incremental loading
* Automate ETL process
* Add performance optimization
* Add indexes and partitioning

---

# 📚 Dataset

Dataset used:

**Olist Brazilian E-commerce Public Dataset**

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

---

# 👩‍💻 Author

**Sejal Karki**

GitHub:
https://github.com/sejalkarko200601-tech

LinkedIn:
(Add your LinkedIn profile link here)

---

## ⭐ If you found this project helpful, feel free to star this repository!
