-- ========================================
-- 01-BASIC-VIEWS.SQL
-- MySQL Views Mastery - Basic View Creation
-- ========================================
-- 🎯 LEARNING OBJECTIVES
-- By the end of this file, you'll understand:
-- • What MySQL Views are and why they're useful
-- • How to create simple views from single tables
-- • How to query views like regular tables
-- • How to modify and drop views
-- • Basic view best practices
-- ========================================
-- 📊 SETUP: Using Our Bookstore Database
-- ========================================
USE bookstore;
-- Let's first see what tables we have
SHOW TABLES;
-- Quick review of our main tables
SELECT 'Authors Table' as Table_Name;
DESCRIBE authors;
SELECT 'Books Table' as Table_Name;
DESCRIBE books;
SELECT 'Customers Table' as Table_Name;
DESCRIBE customers;
-- ========================================
-- 🔍 WHAT ARE VIEWS?
-- ========================================
/*
 A VIEW is a virtual table created by storing a SQL query.
 Think of it as a "saved query" that acts like a table!
 
 Benefits:
 ✅ Simplify complex queries
 ✅ Hide sensitive data  
 ✅ Create reusable code
 ✅ Maintain data consistency
 ✅ Provide different data perspectives
 */
-- ========================================
-- 📝 CREATING YOUR FIRST VIEW
-- ========================================
-- Example 1: Simple Customer View
-- Let's create a view showing customer contact information
CREATE VIEW customer_contacts AS
SELECT customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    country
FROM customers;
-- Now query the view like a regular table!
SELECT *
FROM customer_contacts;
-- ========================================
-- 🎯 VIEWS WITH CALCULATED COLUMNS
-- ========================================
-- Example 2: Book Information with Formatted Price
CREATE VIEW book_catalog AS
SELECT book_id,
    title,
    author_name,
    genre,
    price,
    CONCAT('$', FORMAT(price, 2)) AS formatted_price,
    stock_quantity,
    CASE
        WHEN stock_quantity > 50 THEN 'In Stock'
        WHEN stock_quantity > 0 THEN 'Limited Stock'
        ELSE 'Out of Stock'
    END AS availability_status
FROM books;
-- Query the view
SELECT *
FROM book_catalog;
-- Filter the view results
SELECT title,
    formatted_price,
    availability_status
FROM book_catalog
WHERE genre = 'Fiction';
-- ========================================
-- 🔍 VIEWS WITH FILTERING
-- ========================================
-- Example 3: Available Books Only
CREATE VIEW available_books AS
SELECT book_id,
    title,
    author_name,
    genre,
    price,
    stock_quantity
FROM books
WHERE stock_quantity > 0;
-- Query available books
SELECT *
FROM available_books;
-- Example 4: Premium Books (High-priced items)
CREATE VIEW premium_books AS
SELECT book_id,
    title,
    author_name,
    genre,
    price,
    stock_quantity
FROM books
WHERE price >= 25.00
ORDER BY price DESC;
-- See our premium collection
SELECT *
FROM premium_books;
-- ========================================
-- 📊 CUSTOMER SEGMENTATION VIEWS
-- ========================================
-- Example 5: Customer Location View
CREATE VIEW customer_by_location AS
SELECT country,
    city,
    COUNT(*) as customer_count,
    GROUP_CONCAT(
        CONCAT(first_name, ' ', last_name) SEPARATOR ', '
    ) as customers
FROM customers
GROUP BY country,
    city
ORDER BY country,
    city;
-- See customer distribution
SELECT *
FROM customer_by_location;
-- Example 6: US Customers Only
CREATE VIEW us_customers AS
SELECT customer_id,
    first_name,
    last_name,
    email,
    city,
    state,
    zipcode
FROM customers
WHERE country = 'USA'
ORDER BY state,
    city;
-- Query US customers
SELECT *
FROM us_customers;
-- ========================================
-- 🎨 AUTHOR INFORMATION VIEWS
-- ========================================
-- Example 7: Author Profile View
CREATE VIEW author_profiles AS
SELECT author_id,
    author_name,
    nationality,
    birth_year,
    YEAR(CURDATE()) - birth_year AS current_age,
    biography
FROM authors
WHERE birth_year IS NOT NULL;
-- See author profiles
SELECT author_name,
    nationality,
    current_age
FROM author_profiles
ORDER BY current_age DESC;
-- Example 8: Contemporary Authors (Born after 1950)
CREATE VIEW contemporary_authors AS
SELECT author_id,
    author_name,
    nationality,
    birth_year,
    biography
FROM authors
WHERE birth_year > 1950
ORDER BY birth_year DESC;
-- Query contemporary authors
SELECT *
FROM contemporary_authors;
-- ========================================
-- 📋 VIEWING VIEW INFORMATION
-- ========================================
-- See all views in the current database
SHOW TABLES;
-- Get detailed view information
SHOW CREATE VIEW customer_contacts;
-- View information from information_schema
SELECT table_name,
    view_definition
FROM information_schema.views
WHERE table_schema = 'bookstore';
-- ========================================
-- 🔧 MODIFYING VIEWS
-- ========================================
-- Method 1: CREATE OR REPLACE VIEW
CREATE OR REPLACE VIEW customer_contacts AS
SELECT customer_id,
    CONCAT(first_name, ' ', last_name) AS full_name,
    email,
    phone,
    CONCAT(city, ', ', country) AS location,
    registration_date
FROM customers;
-- Check the updated view
SELECT *
FROM customer_contacts;
-- Method 2: ALTER VIEW (Alternative approach)
-- Note: ALTER VIEW syntax is the same as CREATE OR REPLACE VIEW
ALTER VIEW book_catalog AS
SELECT book_id,
    title,
    author_name,
    genre,
    price,
    CONCAT('$', FORMAT(price, 2)) AS formatted_price,
    stock_quantity,
    CASE
        WHEN stock_quantity > 50 THEN '✅ In Stock'
        WHEN stock_quantity > 0 THEN '⚠️ Limited Stock'
        ELSE '❌ Out of Stock'
    END AS availability_status,
    publication_date
FROM books;
-- ========================================
-- 🎯 PRACTICAL EXERCISES
-- ========================================
-- Exercise 1: Create a view for Fiction books only
-- Your turn! Create a view called 'fiction_books'
CREATE VIEW fiction_books AS
SELECT book_id,
    title,
    author_name,
    price,
    stock_quantity
FROM books
WHERE genre = 'Fiction';
-- Test your view
SELECT *
FROM fiction_books;
-- Exercise 2: Create a customer summary view
-- Include: customer name, email, city, and registration year
CREATE VIEW customer_summary AS
SELECT customer_id,
    CONCAT(first_name, ' ', last_name) AS customer_name,
    email,
    city,
    YEAR(registration_date) AS registration_year
FROM customers;
-- Test your view
SELECT *
FROM customer_summary;
-- Exercise 3: Create a book price categories view
CREATE VIEW book_price_categories AS
SELECT title,
    author_name,
    price,
    CASE
        WHEN price < 15 THEN 'Budget'
        WHEN price < 25 THEN 'Standard'
        ELSE 'Premium'
    END AS price_category
FROM books;
-- Test your view
SELECT *
FROM book_price_categories;
-- ========================================
-- 🧪 TESTING AND VALIDATION
-- ========================================
-- Test 1: Verify view data matches table data
SELECT COUNT(*) as table_count
FROM customers;
SELECT COUNT(*) as view_count
FROM customer_contacts;
-- Test 2: Check if filtering works correctly
SELECT COUNT(*) as all_books
FROM books;
SELECT COUNT(*) as available_books
FROM available_books;
-- Test 3: Verify calculated columns
SELECT title,
    price,
    formatted_price
FROM book_catalog
LIMIT 5;
-- ========================================
-- 🗑️ CLEANING UP VIEWS
-- ========================================
-- Drop a view when you no longer need it
-- DROP VIEW IF EXISTS view_name;
-- Example (commented out):
-- DROP VIEW IF EXISTS customer_contacts;
-- ========================================
-- 📊 VIEW USAGE EXAMPLES
-- ========================================
-- Example: Using views in WHERE clauses
SELECT *
FROM premium_books
WHERE genre = 'Mystery';
-- Example: Using views in ORDER BY
SELECT *
FROM customer_summary
ORDER BY registration_year DESC;
-- Example: Using views with LIMIT
SELECT *
FROM available_books
LIMIT 10;
-- Example: Counting records in views
SELECT 'Total Books' as metric,
    COUNT(*) as count
FROM book_catalog
UNION ALL
SELECT 'Available Books' as metric,
    COUNT(*) as count
FROM available_books
UNION ALL
SELECT 'Premium Books' as metric,
    COUNT(*) as count
FROM premium_books;
-- ========================================
-- 💡 BEST PRACTICES SUMMARY
-- ========================================
/*
 VIEW BEST PRACTICES:
 
 1. 📝 NAMING CONVENTIONS
 • Use descriptive names (customer_contacts, not cc)
 • Use snake_case for consistency
 • Include the purpose (available_books, not books2)
 
 2. 🎯 KEEP VIEWS SIMPLE
 • Single responsibility principle
 • Avoid overly complex queries in basic views
 • Consider performance implications
 
 3. 📚 DOCUMENTATION
 • Add comments explaining the view purpose
 • Document any business logic
 • Specify which tables are involved
 
 4. 🔒 SECURITY CONSIDERATIONS
 • Only expose necessary columns
 • Use views to hide sensitive data
 • Grant permissions on views, not tables
 
 5. ⚡ PERFORMANCE TIPS
 • Views don't store data - they execute queries
 • Complex views can be slow
 • Consider indexes on underlying tables
 • Test with realistic data volumes
 
 6. 🛠️ MAINTENANCE
 • Keep views up to date with table changes
 • Regularly review and optimize view definitions
 • Drop unused views to reduce clutter
 */
-- ========================================
-- 🎉 CONGRATULATIONS!
-- ========================================
/*
 You've completed Basic Views! 🎊
 
 What you've learned:
 ✅ How to create simple views
 ✅ Views with calculated columns
 ✅ Filtering data through views
 ✅ Modifying and dropping views
 ✅ Querying views like tables
 ✅ Basic view best practices
 
 Next Steps:
 🚀 Move to 02-calculated-views.sql for advanced calculations
 🔗 Try 04-join-views.sql for multi-table views
 🛡️ Explore 07-security-views.sql for data protection
 
 Keep practicing and experimenting! 💪
 */
-- Show all our created views
SHOW TABLES;