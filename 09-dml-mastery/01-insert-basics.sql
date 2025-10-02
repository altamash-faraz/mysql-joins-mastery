-- ===============================================
-- MySQL DML Basics - INSERT Operations
-- ===============================================
-- Master the art of adding data to your database
-- From simple inserts to complex bulk operations
-- ===============================================
-- SETUP: Use our e-commerce database
-- ===============================================
USE ecommerce_dev;
-- ===============================================
-- 1. BASIC INSERT OPERATIONS
-- ===============================================
-- 📋 BUSINESS SCENARIO: Customer registration system
-- New customers signing up for our e-commerce platform
-- Simple INSERT with all columns specified
INSERT INTO customers (
        first_name,
        last_name,
        email,
        phone,
        date_of_birth,
        loyalty_points,
        membership_level
    )
VALUES (
        'John',
        'Smith',
        'john.smith@email.com',
        '+1-555-0123',
        '1985-07-15',
        100,
        'Bronze'
    );
-- INSERT without specifying column names (not recommended in production)
-- Must match exact column order
INSERT INTO customers
VALUES (
        NULL,
        -- customer_id (auto-increment)
        'Sarah',
        'Johnson',
        'sarah.johnson@email.com',
        '+1-555-0124',
        100,
        'Silver',
        '1990-03-22',
        NOW(),
        TRUE,
        'Referred by John Smith'
    );
-- 📋 BEST PRACTICE: Always specify column names for clarity and safety
-- ===============================================
-- 2. MULTIPLE ROW INSERTS
-- ===============================================
-- 📋 BUSINESS SCENARIO: Bulk customer import from marketing campaign
-- More efficient than individual INSERT statements
INSERT INTO customers (
        first_name,
        last_name,
        email,
        phone,
        date_of_birth,
        membership_level
    )
VALUES (
        'Mike',
        'Davis',
        'mike.davis@email.com',
        '+1-555-0125',
        '1988-11-10',
        'Bronze'
    ),
    (
        'Emily',
        'Wilson',
        'emily.wilson@email.com',
        '+1-555-0126',
        '1992-05-18',
        'Bronze'
    ),
    (
        'David',
        'Brown',
        'david.brown@email.com',
        '+1-555-0127',
        '1987-09-03',
        'Bronze'
    ),
    (
        'Lisa',
        'Miller',
        'lisa.miller@email.com',
        '+1-555-0128',
        '1991-12-25',
        'Bronze'
    );
-- ✅ PERFORMANCE TIP: Bulk inserts are much faster than individual INSERTs
-- ===============================================
-- 3. INSERT WITH DEFAULT VALUES
-- ===============================================
-- 📋 BUSINESS SCENARIO: Quick customer registration (minimal info)
-- Some columns will use DEFAULT values
INSERT INTO customers (first_name, last_name, email)
VALUES ('Alex', 'Taylor', 'alex.taylor@email.com');
-- Using DEFAULT keyword explicitly
INSERT INTO customers (
        first_name,
        last_name,
        email,
        loyalty_points,
        membership_level,
        registration_date,
        is_active
    )
VALUES (
        'Maria',
        'Garcia',
        'maria.garcia@email.com',
        DEFAULT,
        -- Will use 0
        DEFAULT,
        -- Will use 'Bronze'
        DEFAULT,
        -- Will use CURRENT_TIMESTAMP
        DEFAULT -- Will use TRUE
    );
-- ===============================================
-- 4. CATEGORY AND PRODUCT INSERTION
-- ===============================================
-- 📋 BUSINESS SCENARIO: Setting up product catalog
-- Create categories first, then products
INSERT INTO categories (category_name, description)
VALUES ('Electronics', 'Electronic devices and gadgets'),
    ('Clothing', 'Apparel and fashion items'),
    ('Books', 'Physical and digital books'),
    (
        'Home & Garden',
        'Home improvement and garden supplies'
    ),
    ('Sports', 'Sports equipment and outdoor gear');
-- Insert products with category relationships
INSERT INTO products (
        product_name,
        product_code,
        category_id,
        description,
        price,
        cost,
        stock_quantity,
        minimum_stock
    )
VALUES (
        'iPhone 14 Pro',
        'IPHONE14PRO',
        1,
        'Latest Apple smartphone with advanced camera',
        999.99,
        750.00,
        50,
        10
    ),
    (
        'Samsung Galaxy S23',
        'GALAXY-S23',
        1,
        'Premium Android smartphone',
        849.99,
        650.00,
        30,
        5
    ),
    (
        'MacBook Air M2',
        'MBA-M2',
        1,
        'Lightweight laptop with M2 chip',
        1199.99,
        900.00,
        25,
        5
    ),
    (
        'Nike Air Max 90',
        'NIKE-AM90',
        5,
        'Classic running shoes',
        120.00,
        60.00,
        100,
        20
    ),
    (
        'Levi''s 501 Jeans',
        'LEVIS-501',
        2,
        'Classic straight-leg jeans',
        89.99,
        45.00,
        75,
        15
    );
-- ✅ NOTE: Use single quotes inside strings by doubling them (Levi''s)
-- ===============================================
-- 5. INSERT... SELECT (Copying Data)
-- ===============================================
-- 📋 BUSINESS SCENARIO: Creating a VIP customers table
-- Copy high-value customers to separate table for special treatment
-- First create the VIP table structure
CREATE TABLE vip_customers AS
SELECT *
FROM customers
WHERE 1 = 0;
-- Copy structure only, no data
-- Now copy customers with high loyalty points
INSERT INTO vip_customers
SELECT *
FROM customers
WHERE loyalty_points >= 100;
-- Copy specific columns only
INSERT INTO vip_customers (
        customer_id,
        first_name,
        last_name,
        email,
        loyalty_points
    )
SELECT customer_id,
    first_name,
    last_name,
    email,
    loyalty_points
FROM customers
WHERE membership_level IN ('Gold', 'Platinum');
-- ===============================================
-- 6. INSERT... ON DUPLICATE KEY UPDATE
-- ===============================================
-- 📋 BUSINESS SCENARIO: Customer data synchronization
-- Handle cases where customer might already exist
INSERT INTO customers (
        first_name,
        last_name,
        email,
        phone,
        loyalty_points
    )
VALUES (
        'John',
        'Smith',
        'john.smith@email.com',
        -- This email already exists
        '+1-555-9999',
        200
    ) ON DUPLICATE KEY
UPDATE phone =
VALUES(phone),
    -- Update phone if duplicate
    loyalty_points = loyalty_points +
VALUES(loyalty_points),
    -- Add points
    updated_at = CURRENT_TIMESTAMP;
-- Update timestamp
-- ✅ UPSERT PATTERN: INSERT if new, UPDATE if exists
-- ===============================================
-- 7. HANDLING LARGE DATASETS
-- ===============================================
-- 📋 BUSINESS SCENARIO: Importing large product catalog
-- Generate sample products efficiently
-- Set session variables for bulk operations
SET autocommit = 0;
SET unique_checks = 0;
SET foreign_key_checks = 0;
START TRANSACTION;
-- Bulk insert with generated data
INSERT INTO products (
        product_name,
        product_code,
        category_id,
        price,
        cost,
        stock_quantity
    )
SELECT CONCAT('Product ', n) as product_name,
    CONCAT('PROD-', LPAD(n, 6, '0')) as product_code,
    ((n - 1) % 5) + 1 as category_id,
    -- Cycle through categories 1-5
    ROUND(RAND() * 500 + 10, 2) as price,
    ROUND(RAND() * 300 + 5, 2) as cost,
    FLOOR(RAND() * 100 + 1) as stock_quantity
FROM (
        SELECT a.N + b.N * 10 + 1 n
        FROM (
                SELECT 0 AS N
                UNION ALL
                SELECT 1
                UNION ALL
                SELECT 2
                UNION ALL
                SELECT 3
                UNION ALL
                SELECT 4
                UNION ALL
                SELECT 5
                UNION ALL
                SELECT 6
                UNION ALL
                SELECT 7
                UNION ALL
                SELECT 8
                UNION ALL
                SELECT 9
            ) a,
            (
                SELECT 0 AS N
                UNION ALL
                SELECT 1
                UNION ALL
                SELECT 2
                UNION ALL
                SELECT 3
                UNION ALL
                SELECT 4
                UNION ALL
                SELECT 5
                UNION ALL
                SELECT 6
                UNION ALL
                SELECT 7
                UNION ALL
                SELECT 8
                UNION ALL
                SELECT 9
            ) b
        LIMIT 50 -- Generate 50 products
    ) numbers;
COMMIT;
-- Restore session variables
SET foreign_key_checks = 1;
SET unique_checks = 1;
SET autocommit = 1;
-- ===============================================
-- 8. INSERT WITH SUBQUERIES
-- ===============================================
-- 📋 BUSINESS SCENARIO: Creating orders with calculated values
-- Create orders table first
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM(
        'Pending',
        'Processing',
        'Shipped',
        'Delivered',
        'Cancelled'
    ) DEFAULT 'Pending',
    total_amount DECIMAL(10, 2),
    shipping_address TEXT
);
-- Insert orders using subquery to get customer IDs
INSERT INTO orders (customer_id, total_amount, shipping_address)
SELECT customer_id,
    ROUND(RAND() * 500 + 50, 2) as total_amount,
    CONCAT(
        first_name,
        ' ',
        last_name,
        '\n123 Main St\nAnytown, ST 12345'
    ) as shipping_address
FROM customers
WHERE is_active = TRUE
LIMIT 10;
-- ===============================================
-- 9. ERROR HANDLING AND VALIDATION
-- ===============================================
-- 📋 BUSINESS SCENARIO: Handling insert errors gracefully
-- Example of constraint violation (duplicate email)
-- This will fail due to UNIQUE constraint
-- INSERT INTO customers (first_name, last_name, email) 
-- VALUES ('Test', 'User', 'john.smith@email.com');
-- Use INSERT IGNORE to skip duplicates silently
INSERT IGNORE INTO customers (first_name, last_name, email)
VALUES ('Jane', 'Doe', 'john.smith@email.com'),
    -- Will be ignored (duplicate email)
    ('Bob', 'Wilson', 'bob.wilson@email.com');
-- Will be inserted
-- Check how many rows were actually inserted
SELECT ROW_COUNT() as rows_inserted;
-- ===============================================
-- 10. PRACTICAL EXERCISES
-- ===============================================
-- 🏃‍♂️ EXERCISE 1: Create order_items table and populate it
-- Requirements:
-- 1. Create order_items table with proper structure
-- 2. Insert items for the orders we created
-- 3. Calculate line totals (quantity * unit_price)
-- ✍️ YOUR SOLUTION HERE:
-- 🏃‍♂️ EXERCISE 2: Customer address management
-- Requirements:
-- 1. Create customer_addresses table
-- 2. Insert addresses for existing customers
-- 3. Handle multiple addresses per customer (billing/shipping)
-- ✍️ YOUR SOLUTION HERE:
-- 🏃‍♂️ EXERCISE 3: Product variants
-- Requirements:
-- 1. Create product_variants table (size, color, etc.)
-- 2. Insert variants for existing products
-- 3. Use INSERT... SELECT to create variants efficiently
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- 💡 KEY TAKEAWAYS
-- ===============================================
/*
 🎯 INSERT FUNDAMENTALS:
 ✅ Always specify column names for clarity
 ✅ Use bulk inserts for better performance
 ✅ Handle duplicates with ON DUPLICATE KEY UPDATE
 ✅ Use DEFAULT values appropriately
 ✅ Validate data before insertion
 
 🚀 PERFORMANCE TIPS:
 ✅ Bulk operations are faster than individual inserts
 ✅ Disable checks for large imports (carefully!)
 ✅ Use transactions for data consistency
 ✅ Consider INSERT IGNORE for duplicate handling
 ✅ Use prepared statements for repeated inserts
 
 ⚠️ SAFETY PRACTICES:
 ✅ Always validate input data
 ✅ Use transactions for multi-table inserts
 ✅ Test with small datasets first
 ✅ Handle constraint violations gracefully
 ✅ Monitor for performance impacts
 
 🔄 NEXT STEPS:
 1. Practice with the exercises above
 2. Move to 02-select-fundamentals.sql
 3. Learn UPDATE and DELETE operations
 4. Combine with JOIN operations later
 */
-- View our inserted data
SELECT 'Customers' as table_name,
    COUNT(*) as record_count
FROM customers
UNION ALL
SELECT 'Categories',
    COUNT(*)
FROM categories
UNION ALL
SELECT 'Products',
    COUNT(*)
FROM products
UNION ALL
SELECT 'Orders',
    COUNT(*)
FROM orders;