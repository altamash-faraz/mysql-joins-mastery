-- ========================================
-- 02-CALCULATED-VIEWS.SQL
-- MySQL Views Mastery - Views with Calculations
-- ========================================
-- 🎯 LEARNING OBJECTIVES
-- By the end of this file, you'll understand:
-- • Creating views with mathematical calculations
-- • String manipulation in views
-- • Date and time calculations in views
-- • Conditional logic with CASE statements
-- • Aggregate functions in views
-- • Advanced formatting techniques
-- ========================================
-- 📊 SETUP: Using Our Bookstore Database
-- ========================================
USE bookstore;
-- ========================================
-- 🧮 MATHEMATICAL CALCULATIONS IN VIEWS
-- ========================================
-- Example 1: Book Pricing Analysis View
CREATE VIEW book_pricing_analysis AS
SELECT book_id,
    title,
    author_name,
    price as original_price,
    -- Price calculations
    ROUND(price * 0.9, 2) as discounted_price_10,
    ROUND(price * 0.8, 2) as discounted_price_20,
    ROUND(price * 1.08, 2) as price_with_tax,
    -- Profit margins (assuming 40% cost)
    ROUND(price * 0.6, 2) as estimated_profit,
    ROUND((price * 0.6 / price) * 100, 1) as profit_margin_percent,
    -- Price categories with calculations
    CASE
        WHEN price < 15 THEN CONCAT('Budget ($', FORMAT(price, 2), ')')
        WHEN price < 25 THEN CONCAT('Standard ($', FORMAT(price, 2), ')')
        ELSE CONCAT('Premium ($', FORMAT(price, 2), ')')
    END as price_tier
FROM books;
-- Query the pricing analysis
SELECT *
FROM book_pricing_analysis;
-- Example 2: Inventory Value Analysis
CREATE VIEW inventory_value_analysis AS
SELECT book_id,
    title,
    price,
    stock_quantity,
    -- Value calculations
    (price * stock_quantity) as total_inventory_value,
    -- Reorder calculations
    CASE
        WHEN stock_quantity <= 5 THEN 'Urgent Reorder'
        WHEN stock_quantity <= 15 THEN 'Reorder Soon'
        WHEN stock_quantity <= 30 THEN 'Monitor Stock'
        ELSE 'Well Stocked'
    END as reorder_status,
    -- Recommended order quantity
    CASE
        WHEN stock_quantity <= 5 THEN 100
        WHEN stock_quantity <= 15 THEN 50
        WHEN stock_quantity <= 30 THEN 25
        ELSE 0
    END as recommended_order_qty,
    -- Revenue potential
    ROUND(price * GREATEST(stock_quantity, 10), 2) as revenue_potential
FROM books;
-- Query inventory analysis
SELECT *
FROM inventory_value_analysis
ORDER BY total_inventory_value DESC;
-- ========================================
-- 📝 STRING MANIPULATION IN VIEWS
-- ========================================
-- Example 3: Formatted Book Catalog
CREATE VIEW formatted_book_catalog AS
SELECT book_id,
    -- String formatting
    UPPER(LEFT(title, 1)) as first_letter,
    CONCAT(
        UPPER(LEFT(title, 1)),
        LOWER(SUBSTRING(title, 2))
    ) as title_formatted,
    -- Author name manipulation
    CONCAT(
        UPPER(SUBSTRING_INDEX(author_name, ' ', 1)),
        ', ',
        SUBSTRING_INDEX(author_name, ' ', -1)
    ) as author_last_first,
    -- Title length analysis
    LENGTH(title) as title_length,
    CASE
        WHEN LENGTH(title) < 20 THEN 'Short Title'
        WHEN LENGTH(title) < 40 THEN 'Medium Title'
        ELSE 'Long Title'
    END as title_length_category,
    -- Genre formatting
    CONCAT('📚 ', UPPER(genre)) as formatted_genre,
    -- Book description
    CONCAT(
        title,
        ' by ',
        author_name,
        ' (',
        genre,
        ') - $',
        FORMAT(price, 2)
    ) as book_description,
    -- Search-friendly format
    LOWER(CONCAT(title, ' ', author_name, ' ', genre)) as search_text
FROM books;
-- Query formatted catalog
SELECT title_formatted,
    author_last_first,
    formatted_genre,
    book_description
FROM formatted_book_catalog;
-- Example 4: Customer Name Formatting
CREATE VIEW formatted_customers AS
SELECT customer_id,
    -- Name formatting variations
    CONCAT(first_name, ' ', last_name) as full_name,
    CONCAT(last_name, ', ', first_name) as last_name_first,
    CONCAT(UPPER(LEFT(first_name, 1)), '. ', last_name) as initial_last,
    -- Email domain analysis
    SUBSTRING_INDEX(email, '@', -1) as email_domain,
    CASE
        WHEN email LIKE '%@gmail.%' THEN 'Gmail User'
        WHEN email LIKE '%@yahoo.%' THEN 'Yahoo User'
        WHEN email LIKE '%@outlook.%'
        OR email LIKE '%@hotmail.%' THEN 'Microsoft User'
        ELSE 'Other Provider'
    END as email_provider_type,
    -- Phone formatting (assuming US format)
    CASE
        WHEN phone REGEXP '^[0-9]{10}$' THEN CONCAT(
            '(',
            LEFT(phone, 3),
            ') ',
            SUBSTRING(phone, 4, 3),
            '-',
            RIGHT(phone, 4)
        )
        ELSE phone
    END as formatted_phone,
    -- Address formatting
    CONCAT(
        COALESCE(street_address, ''),
        CASE
            WHEN street_address IS NOT NULL THEN ', '
            ELSE ''
        END,
        city,
        ', ',
        COALESCE(state, country)
    ) as formatted_address
FROM customers;
-- Query formatted customers
SELECT full_name,
    email_provider_type,
    formatted_phone,
    formatted_address
FROM formatted_customers;
-- ========================================
-- 📅 DATE AND TIME CALCULATIONS
-- ========================================
-- Example 5: Customer Timeline Analysis
CREATE VIEW customer_timeline_analysis AS
SELECT customer_id,
    CONCAT(first_name, ' ', last_name) as customer_name,
    registration_date,
    -- Date calculations
    DATEDIFF(CURDATE(), registration_date) as days_since_registration,
    ROUND(DATEDIFF(CURDATE(), registration_date) / 30, 1) as months_since_registration,
    ROUND(DATEDIFF(CURDATE(), registration_date) / 365, 1) as years_since_registration,
    -- Customer lifecycle stage
    CASE
        WHEN DATEDIFF(CURDATE(), registration_date) < 30 THEN '🆕 New Customer'
        WHEN DATEDIFF(CURDATE(), registration_date) < 90 THEN '📈 Growing Customer'
        WHEN DATEDIFF(CURDATE(), registration_date) < 365 THEN '👤 Regular Customer'
        ELSE '⭐ Loyal Customer'
    END as customer_stage,
    -- Registration analysis
    DAYNAME(registration_date) as registration_day_of_week,
    MONTHNAME(registration_date) as registration_month,
    YEAR(registration_date) as registration_year,
    QUARTER(registration_date) as registration_quarter,
    -- Next milestone dates
    DATE_ADD(registration_date, INTERVAL 1 YEAR) as one_year_anniversary,
    CASE
        WHEN DATEDIFF(
            DATE_ADD(registration_date, INTERVAL 1 YEAR),
            CURDATE()
        ) > 0 THEN DATEDIFF(
            DATE_ADD(registration_date, INTERVAL 1 YEAR),
            CURDATE()
        )
        ELSE 0
    END as days_to_anniversary
FROM customers;
-- Query timeline analysis
SELECT customer_name,
    customer_stage,
    months_since_registration,
    registration_day_of_week,
    days_to_anniversary
FROM customer_timeline_analysis
ORDER BY registration_date DESC;
-- Example 6: Book Publication Analysis (if we have publication dates)
CREATE VIEW book_publication_analysis AS
SELECT book_id,
    title,
    author_name,
    publication_date,
    -- Publication age calculations
    CASE
        WHEN publication_date IS NOT NULL THEN DATEDIFF(CURDATE(), publication_date)
        ELSE NULL
    END as days_since_publication,
    CASE
        WHEN publication_date IS NOT NULL THEN ROUND(DATEDIFF(CURDATE(), publication_date) / 365, 1)
        ELSE NULL
    END as years_since_publication,
    -- Book age categories
    CASE
        WHEN publication_date IS NULL THEN 'Unknown Age'
        WHEN DATEDIFF(CURDATE(), publication_date) < 365 THEN '📚 New Release'
        WHEN DATEDIFF(CURDATE(), publication_date) < 1825 THEN '📖 Recent Book'
        WHEN DATEDIFF(CURDATE(), publication_date) < 3650 THEN '📕 Established Book'
        ELSE '📜 Classic Book'
    END as book_age_category,
    -- Publication decade
    CASE
        WHEN publication_date IS NOT NULL THEN CONCAT(FLOOR(YEAR(publication_date) / 10) * 10, 's')
        ELSE 'Unknown'
    END as publication_decade
FROM books;
-- Query publication analysis
SELECT title,
    author_name,
    book_age_category,
    years_since_publication,
    publication_decade
FROM book_publication_analysis
WHERE publication_date IS NOT NULL;
-- ========================================
-- 🔍 AGGREGATE CALCULATIONS IN VIEWS
-- ========================================
-- Example 7: Genre Statistics View
CREATE VIEW genre_statistics AS
SELECT genre,
    -- Basic counts
    COUNT(*) as total_books,
    COUNT(DISTINCT author_name) as unique_authors,
    -- Price statistics
    MIN(price) as lowest_price,
    MAX(price) as highest_price,
    ROUND(AVG(price), 2) as average_price,
    ROUND(STDDEV(price), 2) as price_std_deviation,
    -- Stock statistics
    SUM(stock_quantity) as total_stock,
    ROUND(AVG(stock_quantity), 1) as average_stock,
    -- Inventory value
    ROUND(SUM(price * stock_quantity), 2) as total_inventory_value,
    ROUND(AVG(price * stock_quantity), 2) as avg_book_inventory_value,
    -- Percentage calculations
    ROUND(
        (
            COUNT(*) * 100.0 / (
                SELECT COUNT(*)
                FROM books
            )
        ),
        1
    ) as percentage_of_catalog
FROM books
GROUP BY genre;
-- Query genre statistics
SELECT *
FROM genre_statistics
ORDER BY total_inventory_value DESC;
-- Example 8: Author Performance Analysis
CREATE VIEW author_performance_analysis AS
SELECT author_name,
    -- Book counts
    COUNT(*) as books_count,
    -- Price analysis
    MIN(price) as cheapest_book_price,
    MAX(price) as most_expensive_book_price,
    ROUND(AVG(price), 2) as average_book_price,
    -- Inventory analysis
    SUM(stock_quantity) as total_books_in_stock,
    ROUND(SUM(price * stock_quantity), 2) as total_inventory_value,
    -- Author tier based on inventory value
    CASE
        WHEN SUM(price * stock_quantity) > 1000 THEN '⭐ Premium Author'
        WHEN SUM(price * stock_quantity) > 500 THEN '👤 Popular Author'
        WHEN SUM(price * stock_quantity) > 200 THEN '📚 Standard Author'
        ELSE '🆕 Emerging Author'
    END as author_tier,
    -- Diversity score (number of genres)
    COUNT(DISTINCT genre) as genre_diversity,
    GROUP_CONCAT(
        DISTINCT genre
        ORDER BY genre
    ) as genres_written
FROM books
GROUP BY author_name;
-- Query author performance
SELECT author_name,
    books_count,
    author_tier,
    total_inventory_value,
    genre_diversity,
    genres_written
FROM author_performance_analysis
ORDER BY total_inventory_value DESC;
-- ========================================
-- 🎨 ADVANCED FORMATTING AND DISPLAY
-- ========================================
-- Example 9: Sales Dashboard View
CREATE VIEW sales_dashboard_view AS
SELECT -- Summary metrics
    (
        SELECT COUNT(*)
        FROM books
    ) as total_books_in_catalog,
    (
        SELECT COUNT(DISTINCT author_name)
        FROM books
    ) as total_authors,
    (
        SELECT COUNT(DISTINCT genre)
        FROM books
    ) as total_genres,
    (
        SELECT COUNT(*)
        FROM customers
    ) as total_customers,
    -- Financial metrics
    (
        SELECT ROUND(SUM(price * stock_quantity), 2)
        FROM books
    ) as total_inventory_value,
    (
        SELECT ROUND(AVG(price), 2)
        FROM books
    ) as average_book_price,
    (
        SELECT ROUND(MIN(price), 2)
        FROM books
    ) as lowest_price,
    (
        SELECT ROUND(MAX(price), 2)
        FROM books
    ) as highest_price,
    -- Stock metrics
    (
        SELECT SUM(stock_quantity)
        FROM books
    ) as total_books_in_stock,
    (
        SELECT COUNT(*)
        FROM books
        WHERE stock_quantity = 0
    ) as out_of_stock_books,
    (
        SELECT COUNT(*)
        FROM books
        WHERE stock_quantity <= 5
    ) as low_stock_books,
    -- Formatted summaries
    CONCAT(
        'Catalog: ',
        (
            SELECT COUNT(*)
            FROM books
        ),
        ' books by ',
        (
            SELECT COUNT(DISTINCT author_name)
            FROM books
        ),
        ' authors'
    ) as catalog_summary,
    CONCAT(
        'Inventory Value: $',
        FORMAT(
            (
                SELECT SUM(price * stock_quantity)
                FROM books
            ),
            2
        )
    ) as inventory_summary;
-- Query dashboard
SELECT *
FROM sales_dashboard_view;
-- Example 10: Book Recommendations View
CREATE VIEW book_recommendations AS
SELECT book_id,
    title,
    author_name,
    genre,
    price,
    stock_quantity,
    -- Recommendation score (complex calculation)
    ROUND(
        (
            -- Price attractiveness (lower price = higher score)
            (30 - LEAST(price, 30)) * 0.3 + -- Stock availability 
            LEAST(stock_quantity, 50) * 0.4 + -- Random factor for variety
            (RAND() * 30)
        ),
        2
    ) as recommendation_score,
    -- Recommendation reason
    CASE
        WHEN price < 15
        AND stock_quantity > 20 THEN '💰 Great Value & Available'
        WHEN price < 20
        AND stock_quantity > 30 THEN '📚 Good Deal'
        WHEN stock_quantity > 50 THEN '✅ Well Stocked'
        WHEN price >= 25 THEN '⭐ Premium Choice'
        ELSE '🎯 Recommended'
    END as recommendation_reason,
    -- Customer appeal
    CONCAT(
        CASE
            WHEN price < 15 THEN '💰 Budget-Friendly'
            WHEN price < 25 THEN '💳 Reasonably Priced'
            ELSE '💎 Premium Option'
        END,
        ' • ',
        CASE
            WHEN stock_quantity = 0 THEN '❌ Out of Stock'
            WHEN stock_quantity <= 5 THEN '⚠️ Limited Stock'
            WHEN stock_quantity <= 20 THEN '📦 Available'
            ELSE '✅ In Stock'
        END
    ) as customer_appeal
FROM books
ORDER BY recommendation_score DESC;
-- Query recommendations
SELECT title,
    author_name,
    price,
    recommendation_reason,
    customer_appeal
FROM book_recommendations
LIMIT 10;
-- ========================================
-- 🧪 TESTING CALCULATED VIEWS
-- ========================================
-- Test 1: Verify mathematical calculations
SELECT title,
    original_price,
    discounted_price_10,
    (original_price * 0.9) as manual_calculation,
    ABS(discounted_price_10 - (original_price * 0.9)) as calculation_difference
FROM book_pricing_analysis
LIMIT 5;
-- Test 2: Check string manipulations
SELECT title,
    title_formatted,
    author_last_first,
    LENGTH(title) as actual_length,
    title_length
FROM formatted_book_catalog
LIMIT 5;
-- Test 3: Validate date calculations
SELECT customer_name,
    registration_date,
    days_since_registration,
    DATEDIFF(CURDATE(), registration_date) as manual_calculation
FROM customer_timeline_analysis
LIMIT 5;
-- ========================================
-- 💡 BEST PRACTICES FOR CALCULATED VIEWS
-- ========================================
/*
 CALCULATED VIEWS BEST PRACTICES:
 
 1. 🎯 PERFORMANCE CONSIDERATIONS
 • Complex calculations can slow down queries
 • Consider materializing frequently used calculations
 • Use indexes on underlying columns
 • Test with realistic data volumes
 
 2. 📊 ACCURACY AND PRECISION
 • Use ROUND() for monetary calculations
 • Be careful with NULL values in calculations
 • Test edge cases (zero, negative, very large numbers)
 • Document calculation logic clearly
 
 3. 🔧 MAINTAINABILITY
 • Break complex calculations into steps
 • Use meaningful aliases for calculated fields
 • Comment complex formulas
 • Consider creating helper views for complex logic
 
 4. 📝 DOCUMENTATION
 • Explain business rules behind calculations
 • Document data sources and assumptions
 • Include examples of expected results
 • Note any limitations or known issues
 
 5. 🧪 TESTING
 • Validate calculations with known test cases
 • Check for division by zero errors
 • Test with NULL and empty values
 • Verify date calculations across time zones
 
 6. 🎨 USER EXPERIENCE
 • Format output for human readability
 • Use consistent decimal places
 • Include units in column names or values
 • Provide meaningful category labels
 */
-- ========================================
-- 🎉 CONGRATULATIONS!
-- ========================================
/*
 You've mastered Calculated Views! 🎊
 
 What you've learned:
 ✅ Mathematical calculations in views
 ✅ String manipulation and formatting
 ✅ Date and time calculations
 ✅ Conditional logic with CASE statements
 ✅ Aggregate functions in views
 ✅ Advanced formatting techniques
 ✅ Testing and validation strategies
 
 Next Steps:
 🔗 Try 04-join-views.sql for multi-table calculations
 📊 Explore 05-aggregate-views.sql for advanced statistics
 🛡️ Check out 07-security-views.sql for secure calculations
 
 Keep calculating and creating! 📊💪
 */
-- Show our calculated views
SELECT table_name as view_name,
    'Calculated View' as type
FROM information_schema.views
WHERE table_schema = 'bookstore'
    AND table_name IN (
        'book_pricing_analysis',
        'inventory_value_analysis',
        'formatted_book_catalog',
        'formatted_customers',
        'customer_timeline_analysis',
        'genre_statistics',
        'author_performance_analysis'
    );