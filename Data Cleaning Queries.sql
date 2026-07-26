DROP TABLE IF EXISTS pizza_sales;

CREATE TABLE pizza_sales (
    order_details_id INT PRIMARY KEY,
    order_id INT,
    pizza_id VARCHAR(50),
    quantity INT,
    order_date VARCHAR(50), -- Kept as string to hold raw text safely
    order_time TIME,
    unit_price DECIMAL(10,2),
    total_price DECIMAL(10,2),
    pizza_size VARCHAR(10),
    pizza_category VARCHAR(50),
    pizza_ingredients VARCHAR(255),
    pizza_name VARCHAR(100)
);
SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/User/Downloads/Final Projects/SQL Final Project/pizza_sales.csv'
INTO TABLE pizza_sales
FIELDS TERMINATED BY ',' 
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;


SET SESSION sql_mode = '';
SET SQL_SAFE_UPDATES = 0;

-- 1. Clean hidden carriage returns/newlines
UPDATE pizza_sales 
SET order_date = TRIM(REPLACE(REPLACE(order_date, '\r', ''), '\n', ''));

-- 2. Multi-pattern conversion
UPDATE pizza_sales 
SET order_date = CASE 
    -- Format: DD-MM-YYYY (e.g., 31-12-2015)
    WHEN order_date LIKE '%-%-%' AND STR_TO_DATE(order_date, '%d-%m-%Y') IS NOT NULL 
        THEN STR_TO_DATE(order_date, '%d-%m-%Y')
    -- Format: YYYY-MM-DD (e.g., 2015-12-31)
    WHEN order_date LIKE '%-%-%' AND STR_TO_DATE(order_date, '%Y-%m-%d') IS NOT NULL 
        THEN STR_TO_DATE(order_date, '%Y-%m-%d')
    -- Format: DD/MM/YYYY (e.g., 31/12/2015)
    WHEN order_date LIKE '%/%/%' AND STR_TO_DATE(order_date, '%d/%m/%Y') IS NOT NULL 
        THEN STR_TO_DATE(order_date, '%d/%m/%Y')
    -- Format: MM/DD/YYYY (e.g., 12/31/2015)
    WHEN order_date LIKE '%/%/%' AND STR_TO_DATE(order_date, '%m/%d/%Y') IS NOT NULL 
        THEN STR_TO_DATE(order_date, '%m/%d/%Y')
    ELSE order_date
END;

-- 3. Modify column data type to real DATE
ALTER TABLE pizza_sales 
MODIFY COLUMN order_date DATE;

SET SQL_SAFE_UPDATES = 1;

SELECT DISTINCT order_date 
FROM pizza_sales 
ORDER BY order_date ASC 
LIMIT 10;