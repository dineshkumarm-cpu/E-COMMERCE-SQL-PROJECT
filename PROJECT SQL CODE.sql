use ecommerce;
-- DATASET UPLOAD USING CREATE TABLE
CREATE TABLE olist_orders(
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);
CREATE TABLE olist_order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);
SHOW VARIABLES LIKE 'secure_file_priv';
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE olist_orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
order_id,
customer_id,
order_status,
@order_purchase_timestamp,
@order_approved_at,
@order_delivered_carrier_date,
@order_delivered_customer_date,
@order_estimated_delivery_date
)
SET
order_purchase_timestamp = NULLIF(@order_purchase_timestamp, ''),
order_approved_at = NULLIF(@order_approved_at, ''),
order_delivered_carrier_date = NULLIF(@order_delivered_carrier_date, ''),
order_delivered_customer_date = NULLIF(@order_delivered_customer_date, ''),
order_estimated_delivery_date = NULLIF(@order_estimated_delivery_date, '');
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

CREATE TABLE olist_products (
    product_id VARCHAR(50),
    product_category_name varchar(50),
    product_name_lenght INT,
    product_description_lenght int,
    product_photos_qty int,
    product_weight_g int,
    product_length_cm int,
    product_height_cm int,
    product_width_cm int
);
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE olist_products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    product_category_name,
    @product_name_lenght,
    @product_description_lenght,
    @product_photos_qty,
    @product_weight_g,
    @product_length_cm,
    @product_height_cm,
    @product_width_cm
)
SET
    product_name_lenght = NULLIF(@product_name_lenght, ''),
    product_description_lenght = NULLIF(@product_description_lenght, ''),
    product_photos_qty = NULLIF(@product_photos_qty, ''),
    product_weight_g = NULLIF(@product_weight_g, ''),
    product_length_cm = NULLIF(@product_length_cm, ''),
    product_height_cm = NULLIF(@product_height_cm, ''),
    product_width_cm = NULLIF(@product_width_cm, '');

CREATE TABLE olist_customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);
 
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
customer_id,
customer_unique_id,
@customer_zip_code_prefix,
@customer_city,
@customer_state
)
SET
customer_zip_code_prefix = NULLIF(@customer_zip_code_prefix, ''),
customer_city = NULLIF(@customer_city, ''),
customer_state = NULLIF(@customer_state, '');

CREATE TABLE olist_order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
order_id,
@payment_sequential,
@payment_type,
@payment_installments,
@payment_value
)
SET
payment_sequential = NULLIF(@payment_sequential, ''),
payment_type = NULLIF(@payment_type, ''),
payment_installments = NULLIF(@payment_installments, ''),
payment_value = NULLIF(@payment_value, '');

select count(*) from olist_products;
select count(*) from olist_order_items;
select count(*) from olist_orders;
select count(*) from product_category_name_translation;
select count(*) from olist_customers;

select distinct count(*) from olist_orders o
left join olist_order_items i 
on o.order_id=i.order_id;

-- 1. Which product category has the highest return rate? ----
WITH category_returns AS (
    SELECT 
        p.product_category_name,
        COUNT(*) AS total_orders,

        SUM(CASE 
            WHEN o.order_status IN ('canceled','unavailable') 
            THEN 1 ELSE 0 
        END) AS returned_orders

    FROM olist_orders o
    JOIN olist_order_items oi 
        ON o.order_id = oi.order_id
    JOIN olist_products p 
        ON oi.product_id = p.product_id

    WHERE p.product_category_name IS NOT NULL

    GROUP BY p.product_category_name
    having count(*) > 50
),

return_rates AS (
    SELECT 
        product_category_name,
        total_orders,
        returned_orders,

        ROUND((returned_orders / total_orders) * 100, 2) AS return_rate
    FROM category_returns
)

SELECT *,
RANK() OVER (ORDER BY return_rate DESC) AS rank_position
FROM return_rates
limit 1;


-- 2. Which city generates the most revenue? --
WITH city_revenue AS (
    SELECT 
        c.customer_city,
        SUM(oi.price) AS total_revenue
    FROM olist_orders o
    JOIN olist_order_items oi ON o.order_id = oi.order_id
    JOIN olist_customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_city
)

SELECT *
FROM (
    SELECT *,
           RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
    FROM city_revenue
) ranked
WHERE revenue_rank = 1;


-- 3. Who are the top 10 customers by lifetime value? --

WITH customer_ltv AS (
    SELECT 
        c.customer_id,
        SUM(oi.price) AS lifetime_value
    FROM olist_orders o
    JOIN olist_order_items oi 
        ON o.order_id = oi.order_id
    JOIN olist_customers c 
        ON o.customer_id = c.customer_id
    GROUP BY c.customer_id
),

ranked_customers AS (
    SELECT *,
           RANK() OVER (ORDER BY lifetime_value DESC) AS ltv_rank
    FROM customer_ltv
)

SELECT * FROM ranked_customers
WHERE ltv_rank <= 10;


-- 4. Which sellers have the worst average delivery time? --
WITH delivery_time AS (
    SELECT 
        oi.seller_id,
        o.order_id,
        DATEDIFF(o.order_delivered_customer_date, 
                 o.order_purchase_timestamp) AS delivery_days
    FROM olist_orders o
    JOIN olist_order_items oi 
        ON o.order_id = oi.order_id

    WHERE o.order_delivered_customer_date IS NOT NULL
),

avg_delivery AS (
    SELECT 
        seller_id,
        AVG(delivery_days) AS avg_delivery_days
    FROM delivery_time
    GROUP BY seller_id
),

ranked_sellers AS (
    SELECT *,
           RANK() OVER (ORDER BY avg_delivery_days DESC) AS delivery_rank
    FROM avg_delivery
)

SELECT *
FROM ranked_sellers
WHERE delivery_rank <= 3;


-- 5. What is the month-over-month revenue trend for the last 12 months? --

SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    
    SUM(oi.price) AS total_revenue,

    -- Previous month revenue
    LAG(SUM(oi.price)) OVER (
        ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
    ) AS prev_month_revenue,

    -- MoM growth %
    ROUND(
        (
            (SUM(oi.price) - LAG(SUM(oi.price)) OVER (
                ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
            )) 
            / LAG(SUM(oi.price)) OVER (
                ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
            )
        ) * 100, 2
    ) AS mom_growth_percent

FROM olist_orders o
JOIN olist_order_items oi 
    ON o.order_id = oi.order_id
GROUP BY month
ORDER BY month DESC
LIMIT 12;


-- 6. Which payment method is most preferred by high-value customers? --

WITH customer_ltv AS (
    SELECT 
        o.customer_id,
        SUM(oi.price) AS total_spent
    FROM olist_orders o
    JOIN olist_order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY o.customer_id
),

high_value_customers AS (
    SELECT *
    FROM customer_ltv
    WHERE total_spent > 5000   
),

payment_usage AS (
    SELECT 
        p.payment_type,
        COUNT(*) AS usage_count
    FROM high_value_customers h
    JOIN olist_orders o 
        ON h.customer_id = o.customer_id
    JOIN olist_order_payments p 
        ON o.order_id = p.order_id
    GROUP BY p.payment_type
)

SELECT *,
RANK() OVER (ORDER BY usage_count DESC) AS rank_position
FROM payment_usage
limit 1;

-- 7. Which top 3 cities have the highest cancellation/return rates despite high order volumes?
WITH city_orders AS (
    SELECT 
        c.customer_city,
        COUNT(o.order_id) AS total_orders,

        SUM(CASE 
            WHEN o.order_status IN ('canceled','unavailable') 
            THEN 1 ELSE 0 
        END) AS returned_orders

    FROM olist_orders o
    JOIN olist_customers c 
        ON o.customer_id = c.customer_id

    GROUP BY c.customer_city
    HAVING COUNT(o.order_id) > 100   -- avoid small data
),

city_return_rate AS (
    SELECT 
        customer_city,
        total_orders,
        returned_orders,
        ROUND((returned_orders / total_orders) * 100, 2) AS return_rate
    FROM city_orders
)

SELECT *,
RANK() OVER (ORDER BY return_rate DESC, total_orders asc) AS risk_rank
FROM city_return_rate
LIMIT 3;