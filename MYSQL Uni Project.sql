CREATE DATABASE Uni_Project_db;
USE Uni_Project_db;

CREATE TABLE brands (
    id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(50),
    logo_url VARCHAR(255),
    description TEXT
);
select count(*) from brands;
CREATE TABLE categories (
    id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100),
    parent_id VARCHAR(10) REFERENCES categories(id),
    description TEXT
);
select count(*) from categories;
CREATE TABLE suppliers (
    id VARCHAR(10) PRIMARY KEY,
    name VARCHAR(100),
    contact_name VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    address VARCHAR(150)
);
select count(*) from suppliers;
CREATE TABLE customers (
    id VARCHAR(15) PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address VARCHAR(150),
    created_at DATE
);
select count(*) from customers;
drop table customers;
CREATE TABLE products (
    id VARCHAR(15) PRIMARY KEY,
    brand_id VARCHAR(10) REFERENCES brands(id),
    category_id VARCHAR(10) REFERENCES categories(id),
    name VARCHAR(150),
    sku VARCHAR(50),
    description TEXT,
    base_price DECIMAL(12, 2)
);
select count(*) from products;
CREATE TABLE product_variants (
    id VARCHAR(15) PRIMARY KEY,
    product_id VARCHAR(15) REFERENCES products(id),
    ram VARCHAR(20),
    storage VARCHAR(20),
    color VARCHAR(30),
    sku_variant VARCHAR(80),
    price_modifier DECIMAL(10, 2)
);
select count(*) from product_variants;

CREATE TABLE sales_order_items (
    id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15) REFERENCES sales_orders(id),
    variant_id VARCHAR(15) REFERENCES product_variants(id),
    quantity INT,
    unit_price DECIMAL(12, 2)
);
select count(*) from sales_order_items;
CREATE TABLE purchase_order_items (
    id VARCHAR(15) PRIMARY KEY,
    order_id VARCHAR(15),
    variant_id VARCHAR(15) REFERENCES product_variants(id),
    quantity_ordered INT,
    quantity_received INT,
    unit_cost DECIMAL(12, 2)
);
select count(*) from purchase_order_items;
USE electronics_project_db;

-- ============================================================================
-- QUESTION 1: What is the total units sold and total sales revenue for each brand?
-- ============================================================================

-- 1.1 Using Basic Functions (SUM, ROUND, UPPER)
SELECT 
    UPPER(b.name) AS brand_name,
    SUM(soi.quantity) AS total_units,
    ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id
GROUP BY b.name;

-- 1.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    b.name AS brand_name,
    SUM(soi.quantity) AS total_units,
    ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id
GROUP BY b.name
ORDER BY total_revenue DESC
LIMIT 5;

-- 1.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_brand_sales AS
SELECT 
    b.name AS brand_name,
    soi.quantity,
    (soi.quantity * soi.unit_price) AS revenue
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id;

SELECT brand_name, total_units, total_revenue
FROM (
    SELECT 
        brand_name, 
        SUM(quantity) AS total_units, 
        ROUND(SUM(revenue), 2) AS total_revenue
    FROM v_brand_sales
    GROUP BY brand_name
) AS sub
WHERE total_revenue > (SELECT AVG(quantity * unit_price) FROM sales_order_items)
ORDER BY total_revenue DESC
LIMIT 5;

-- 1.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_top_brands;
DELIMITER //
CREATE PROCEDURE get_top_brands()
BEGIN
    WITH brand_cte AS (
        SELECT 
            b.name AS brand_name,
            SUM(soi.quantity) AS total_units,
            ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
        FROM brands b
        JOIN products p ON b.id = p.brand_id
        JOIN product_variants pv ON p.id = pv.product_id
        JOIN sales_order_items soi ON pv.id = soi.variant_id
        GROUP BY b.name
    )
    SELECT * FROM brand_cte
    ORDER BY total_revenue DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_top_brands();


-- ============================================================================
-- QUESTION 2: How many products are in each category, and what is their average price?
-- ============================================================================

-- 2.1 Using Basic Functions (COUNT, AVG, ROUND)
SELECT 
    c.name AS category_name,
    COUNT(p.id) AS total_products,
    ROUND(AVG(p.base_price), 2) AS avg_price
FROM categories c
JOIN products p ON c.id = p.category_id
GROUP BY c.name;

-- 2.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    c.name AS category_name,
    COUNT(p.id) AS total_products,
    ROUND(AVG(p.base_price), 2) AS avg_price
FROM categories c
JOIN products p ON c.id = p.category_id
GROUP BY c.name
ORDER BY total_products DESC
LIMIT 5;

-- 2.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_category_products AS
SELECT 
    c.name AS category_name,
    p.id AS product_id,
    p.base_price
FROM categories c
JOIN products p ON c.id = p.category_id;

SELECT category_name, total_products, avg_price
FROM (
    SELECT 
        category_name, 
        COUNT(product_id) AS total_products, 
        ROUND(AVG(base_price), 2) AS avg_price
    FROM v_category_products
    GROUP BY category_name
) AS sub
WHERE total_products > (SELECT 0)
ORDER BY total_products DESC
LIMIT 5;

-- 2.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_category_stats;
DELIMITER //
CREATE PROCEDURE get_category_stats()
BEGIN
    WITH category_cte AS (
        SELECT 
            c.name AS category_name,
            COUNT(p.id) AS total_products,
            ROUND(AVG(p.base_price), 2) AS avg_price
        FROM categories c
        JOIN products p ON c.id = p.category_id
        GROUP BY c.name
    )
    SELECT * FROM category_cte
    ORDER BY total_products DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_category_stats();


-- ============================================================================
-- QUESTION 3: Which products have the highest variant selling price (base_price + price_modifier)?
-- ============================================================================

-- 3.1 Using Basic Functions (MAX, COUNT, ROUND)
SELECT 
    p.name AS product_name,
    ROUND(MAX(p.base_price + pv.price_modifier), 2) AS highest_price,
    COUNT(pv.id) AS total_variants
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
GROUP BY p.name;

-- 3.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    p.name AS product_name,
    ROUND(MAX(p.base_price + pv.price_modifier), 2) AS highest_price,
    COUNT(pv.id) AS total_variants
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
GROUP BY p.name
ORDER BY highest_price DESC
LIMIT 5;

-- 3.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_product_prices AS
SELECT 
    p.name AS product_name,
    pv.id AS variant_id,
    (p.base_price + pv.price_modifier) AS final_price
FROM products p
JOIN product_variants pv ON p.id = pv.product_id;

SELECT product_name, highest_price, total_variants
FROM (
    SELECT 
        product_name, 
        ROUND(MAX(final_price), 2) AS highest_price, 
        COUNT(variant_id) AS total_variants
    FROM v_product_prices
    GROUP BY product_name
) AS sub
WHERE highest_price > (SELECT AVG(base_price) FROM products)
ORDER BY highest_price DESC
LIMIT 5;

-- 3.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_expensive_products;
DELIMITER //
CREATE PROCEDURE get_expensive_products()
BEGIN
    WITH price_cte AS (
        SELECT 
            p.name AS product_name,
            ROUND(MAX(p.base_price + pv.price_modifier), 2) AS highest_price,
            COUNT(pv.id) AS total_variants
        FROM products p
        JOIN product_variants pv ON p.id = pv.product_id
        GROUP BY p.name
    )
    SELECT * FROM price_cte
    ORDER BY highest_price DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_expensive_products();


-- ============================================================================
-- QUESTION 4: Which purchase orders have the highest pending (unreceived) quantity?
-- ============================================================================

-- 4.1 Using Basic Functions (SUM, ROUND)
SELECT 
    order_id,
    SUM(quantity_ordered) AS ordered_qty,
    SUM(quantity_received) AS received_qty,
    SUM(quantity_ordered - quantity_received) AS pending_qty,
    ROUND(SUM((quantity_ordered - quantity_received) * unit_cost), 2) AS pending_cost
FROM purchase_order_items
GROUP BY order_id;

-- 4.2 Using Clauses (GROUP BY, HAVING, ORDER BY, LIMIT)
SELECT 
    order_id,
    SUM(quantity_ordered) AS ordered_qty,
    SUM(quantity_received) AS received_qty,
    SUM(quantity_ordered - quantity_received) AS pending_qty,
    ROUND(SUM((quantity_ordered - quantity_received) * unit_cost), 2) AS pending_cost
FROM purchase_order_items
GROUP BY order_id
HAVING pending_qty > 0
ORDER BY pending_qty DESC
LIMIT 5;

-- 4.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_pending_orders AS
SELECT 
    order_id,
    quantity_ordered,
    quantity_received,
    (quantity_ordered - quantity_received) AS pending_qty,
    ((quantity_ordered - quantity_received) * unit_cost) AS pending_cost
FROM purchase_order_items;

SELECT order_id, ordered_qty, received_qty, pending_qty, pending_cost
FROM (
    SELECT 
        order_id,
        SUM(quantity_ordered) AS ordered_qty,
        SUM(quantity_received) AS received_qty,
        SUM(pending_qty) AS pending_qty,
        ROUND(SUM(pending_cost), 2) AS pending_cost
    FROM v_pending_orders
    GROUP BY order_id
) AS sub
WHERE pending_qty > (SELECT 0)
ORDER BY pending_qty DESC
LIMIT 5;

-- 4.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_pending_pos;
DELIMITER //
CREATE PROCEDURE get_pending_pos()
BEGIN
    WITH po_cte AS (
        SELECT 
            order_id,
            SUM(quantity_ordered) AS ordered_qty,
            SUM(quantity_received) AS received_qty,
            SUM(quantity_ordered - quantity_received) AS pending_qty,
            ROUND(SUM((quantity_ordered - quantity_received) * unit_cost), 2) AS pending_cost
        FROM purchase_order_items
        GROUP BY order_id
    )
    SELECT * FROM po_cte
    WHERE pending_qty > 0
    ORDER BY pending_qty DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_pending_pos();


-- ============================================================================
-- QUESTION 5: Which product variants generated the highest sales revenue?
-- ============================================================================

-- 5.1 Using Basic Functions (SUM, ROUND, CONCAT)
SELECT 
    CONCAT(p.name, ' (', pv.sku_variant, ')') AS variant_details,
    SUM(soi.quantity) AS units_sold,
    ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id
GROUP BY p.name, pv.sku_variant;

-- 5.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    p.name AS product_name,
    pv.sku_variant,
    SUM(soi.quantity) AS units_sold,
    ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id
GROUP BY p.name, pv.sku_variant
ORDER BY total_revenue DESC
LIMIT 5;

-- 5.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_variant_sales AS
SELECT 
    p.name AS product_name,
    pv.sku_variant,
    soi.quantity,
    (soi.quantity * soi.unit_price) AS revenue
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
JOIN sales_order_items soi ON pv.id = soi.variant_id;

SELECT product_name, sku_variant, units_sold, total_revenue
FROM (
    SELECT 
        product_name,
        sku_variant,
        SUM(quantity) AS units_sold,
        ROUND(SUM(revenue), 2) AS total_revenue
    FROM v_variant_sales
    GROUP BY product_name, sku_variant
) AS sub
WHERE total_revenue > (SELECT AVG(quantity * unit_price) FROM sales_order_items)
ORDER BY total_revenue DESC
LIMIT 5;

-- 5.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_top_variants;
DELIMITER //
CREATE PROCEDURE get_top_variants()
BEGIN
    WITH variant_cte AS (
        SELECT 
            p.name AS product_name,
            pv.sku_variant,
            SUM(soi.quantity) AS units_sold,
            ROUND(SUM(soi.quantity * soi.unit_price), 2) AS total_revenue
        FROM products p
        JOIN product_variants pv ON p.id = pv.product_id
        JOIN sales_order_items soi ON pv.id = soi.variant_id
        GROUP BY p.name, pv.sku_variant
    )
    SELECT * FROM variant_cte
    ORDER BY total_revenue DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_top_variants();


-- ============================================================================
-- QUESTION 6: How many suppliers are located in each city?
-- ============================================================================

-- 6.1 Using Basic Functions (COUNT, UPPER)
SELECT 
    UPPER(address) AS city,
    COUNT(id) AS supplier_count
FROM suppliers
GROUP BY address;

-- 6.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    address AS city,
    COUNT(id) AS supplier_count
FROM suppliers
GROUP BY address
ORDER BY supplier_count DESC, city ASC
LIMIT 5;

-- 6.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_supplier_cities AS
SELECT 
    address AS city,
    id AS supplier_id
FROM suppliers;

SELECT city, supplier_count
FROM (
    SELECT 
        city, 
        COUNT(supplier_id) AS supplier_count
    FROM v_supplier_cities
    GROUP BY city
) AS sub
WHERE supplier_count = (SELECT MAX(cnt) FROM (SELECT COUNT(id) AS cnt FROM suppliers GROUP BY address) AS t)
ORDER BY city ASC
LIMIT 5;

-- 6.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_supplier_cities;
DELIMITER //
CREATE PROCEDURE get_supplier_cities()
BEGIN
    WITH city_cte AS (
        SELECT 
            address AS city,
            COUNT(id) AS supplier_count
        FROM suppliers
        GROUP BY address
    )
    SELECT * FROM city_cte
    ORDER BY supplier_count DESC, city ASC
    LIMIT 5;
END //
DELIMITER ;

CALL get_supplier_cities();


-- ============================================================================
-- QUESTION 7: How many product variants exist for each color, and what is their average price?
-- ============================================================================

-- 7.1 Using Basic Functions (COUNT, AVG, ROUND)
SELECT 
    pv.color,
    COUNT(pv.id) AS total_variants,
    ROUND(AVG(p.base_price + pv.price_modifier), 2) AS avg_price
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
GROUP BY pv.color;

-- 7.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    pv.color,
    COUNT(pv.id) AS total_variants,
    ROUND(AVG(p.base_price + pv.price_modifier), 2) AS avg_price
FROM products p
JOIN product_variants pv ON p.id = pv.product_id
GROUP BY pv.color
ORDER BY total_variants DESC
LIMIT 5;

-- 7.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_color_variants AS
SELECT 
    pv.color,
    pv.id AS variant_id,
    (p.base_price + pv.price_modifier) AS final_price
FROM products p
JOIN product_variants pv ON p.id = pv.product_id;

SELECT color, total_variants, avg_price
FROM (
    SELECT 
        color, 
        COUNT(variant_id) AS total_variants, 
        ROUND(AVG(final_price), 2) AS avg_price
    FROM v_color_variants
    GROUP BY color
) AS sub
WHERE total_variants > (SELECT 0)
ORDER BY total_variants DESC
LIMIT 5;

-- 7.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_color_stats;
DELIMITER //
CREATE PROCEDURE get_color_stats()
BEGIN
    WITH color_cte AS (
        SELECT 
            pv.color,
            COUNT(pv.id) AS total_variants,
            ROUND(AVG(p.base_price + pv.price_modifier), 2) AS avg_price
        FROM products p
        JOIN product_variants pv ON p.id = pv.product_id
        GROUP BY pv.color
    )
    SELECT * FROM color_cte
    ORDER BY total_variants DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_color_stats();


-- ============================================================================
-- QUESTION 8: Which brands have the highest total purchase order spending?
-- ============================================================================

-- 8.1 Using Basic Functions (SUM, ROUND)
SELECT 
    b.name AS brand_name,
    SUM(poi.quantity_ordered) AS total_ordered_units,
    ROUND(SUM(poi.quantity_ordered * poi.unit_cost), 2) AS total_spend
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN purchase_order_items poi ON pv.id = poi.variant_id
GROUP BY b.name;

-- 8.2 Using Clauses (GROUP BY, ORDER BY, LIMIT)
SELECT 
    b.name AS brand_name,
    SUM(poi.quantity_ordered) AS total_ordered_units,
    ROUND(SUM(poi.quantity_ordered * poi.unit_cost), 2) AS total_spend
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN purchase_order_items poi ON pv.id = poi.variant_id
GROUP BY b.name
ORDER BY total_spend DESC
LIMIT 5;

-- 8.3 Using View, Derived Table, and Subqueries
CREATE OR REPLACE VIEW v_brand_purchases AS
SELECT 
    b.name AS brand_name,
    poi.quantity_ordered,
    (poi.quantity_ordered * poi.unit_cost) AS cost
FROM brands b
JOIN products p ON b.id = p.brand_id
JOIN product_variants pv ON p.id = pv.product_id
JOIN purchase_order_items poi ON pv.id = poi.variant_id;

SELECT brand_name, total_ordered_units, total_spend
FROM (
    SELECT 
        brand_name, 
        SUM(quantity_ordered) AS total_ordered_units, 
        ROUND(SUM(cost), 2) AS total_spend
    FROM v_brand_purchases
    GROUP BY brand_name
) AS sub
WHERE total_spend > (SELECT AVG(quantity_ordered * unit_cost) FROM purchase_order_items)
ORDER BY total_spend DESC
LIMIT 5;

-- 8.4 Using Stored Procedure and CTE
DROP PROCEDURE IF EXISTS get_brand_po_spend;
DELIMITER //
CREATE PROCEDURE get_brand_po_spend()
BEGIN
    WITH po_brand_cte AS (
        SELECT 
            b.name AS brand_name,
            SUM(poi.quantity_ordered) AS total_ordered_units,
            ROUND(SUM(poi.quantity_ordered * poi.unit_cost), 2) AS total_spend
        FROM brands b
        JOIN products p ON b.id = p.brand_id
        JOIN product_variants pv ON p.id = pv.product_id
        JOIN purchase_order_items poi ON pv.id = poi.variant_id
        GROUP BY b.name
    )
    SELECT * FROM po_brand_cte
    ORDER BY total_spend DESC
    LIMIT 5;
END //
DELIMITER ;

CALL get_brand_po_spend();