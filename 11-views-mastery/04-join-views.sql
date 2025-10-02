-- ========================================
-- 04-JOIN-VIEWS.SQL
-- MySQL Views Mastery - Multi-Table Join Views
-- ========================================
-- 🎯 LEARNING OBJECTIVES
-- By the end of this file, you'll understand:
-- • Creating views with INNER JOINs
-- • Using LEFT and RIGHT JOINs in views
-- • Complex multi-table relationships in views
-- • Performance considerations for join views
-- • Best practices for maintainable join views
-- ========================================
-- 📊 SETUP: Using Our Bookstore Database
-- ========================================
USE bookstore;
-- Let's review our table relationships
SELECT 'Table Relationships Overview' as info;
DESCRIBE books;
DESCRIBE authors;
DESCRIBE customers;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE reviews;
-- ========================================
-- 🔗 BASIC INNER JOIN VIEWS
-- ========================================
-- Example 1: Complete Book Information with Author Details
CREATE VIEW complete_book_info AS
SELECT b.book_id,
    b.title,
    b.genre,
    b.price,
    b.stock_quantity,
    b.publication_date,
    -- Author information
    a.author_id,
    a.author_name,
    a.nationality as author_nationality,
    a.birth_year as author_birth_year,
    a.biography as author_biography,
    -- Calculated fields
    CONCAT(b.title, ' by ', a.author_name) as book_title_author,
    CASE
        WHEN a.birth_year IS NOT NULL THEN YEAR(CURDATE()) - a.birth_year
        ELSE NULL
    END as author_current_age,
    -- Availability status
    CASE
        WHEN b.stock_quantity > 20 THEN '✅ Well Stocked'
        WHEN b.stock_quantity > 0 THEN '⚠️ Limited Stock'
        ELSE '❌ Out of Stock'
    END as availability_status
FROM books b
    INNER JOIN authors a ON b.author_id = a.author_id;
-- Query complete book information
SELECT *
FROM complete_book_info;
-- Filter examples
SELECT book_title_author,
    price,
    author_nationality,
    availability_status
FROM complete_book_info
WHERE author_nationality = 'American'
ORDER BY price DESC;
-- Example 2: Customer Order Summary View
CREATE VIEW customer_order_summary AS
SELECT c.customer_id,
    c.first_name,
    c.last_name,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    c.city,
    c.country,
    -- Order information
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    -- Calculated fields
    DATEDIFF(CURDATE(), o.order_date) as days_since_order,
    CASE
        WHEN o.order_status = 'pending' THEN '⏳ Processing'
        WHEN o.order_status = 'shipped' THEN '🚚 In Transit'
        WHEN o.order_status = 'delivered' THEN '✅ Delivered'
        WHEN o.order_status = 'cancelled' THEN '❌ Cancelled'
        ELSE '❓ Unknown'
    END as status_display,
    -- Customer analysis
    CASE
        WHEN o.total_amount > 100 THEN '💎 High Value Order'
        WHEN o.total_amount > 50 THEN '💰 Medium Value Order'
        ELSE '💳 Standard Order'
    END as order_value_tier
FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id;
-- Query customer orders
SELECT customer_name,
    order_date,
    total_amount,
    status_display,
    order_value_tier
FROM customer_order_summary
ORDER BY order_date DESC;
-- ========================================
-- 🔄 LEFT JOIN VIEWS (Including All Records)
-- ========================================
-- Example 3: All Customers with Their Order History
CREATE VIEW customers_with_orders AS
SELECT c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    c.registration_date,
    c.city,
    c.country,
    -- Order information (may be NULL for customers with no orders)
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    -- Calculate customer metrics
    CASE
        WHEN o.order_id IS NULL THEN '👤 No Orders Yet'
        WHEN COUNT(o.order_id) = 1 THEN '🆕 First Time Buyer'
        WHEN COUNT(o.order_id) <= 3 THEN '📈 Regular Customer'
        ELSE '⭐ Loyal Customer'
    END as customer_type,
    -- Days since last order
    CASE
        WHEN o.order_date IS NULL THEN NULL
        ELSE DATEDIFF(CURDATE(), MAX(o.order_date))
    END as days_since_last_order
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.registration_date,
    c.city,
    c.country,
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status;
-- Query all customers
SELECT customer_name,
    customer_type,
    COALESCE(total_amount, 0) as order_amount,
    days_since_last_order
FROM customers_with_orders
ORDER BY customer_name;
-- Example 4: All Books with Their Review Information
CREATE VIEW books_with_reviews AS
SELECT b.book_id,
    b.title,
    b.author_name,
    b.genre,
    b.price,
    b.stock_quantity,
    -- Review information (may be NULL for books with no reviews)
    r.review_id,
    r.rating,
    r.review_text,
    r.review_date,
    -- Customer who wrote the review
    CONCAT(c.first_name, ' ', c.last_name) as reviewer_name,
    -- Review analysis
    CASE
        WHEN r.rating IS NULL THEN '📝 No Reviews'
        WHEN r.rating >= 4 THEN '⭐ Highly Rated'
        WHEN r.rating >= 3 THEN '👍 Good Rating'
        WHEN r.rating >= 2 THEN '👎 Mixed Reviews'
        ELSE '🔻 Poor Rating'
    END as review_category,
    -- Review recency
    CASE
        WHEN r.review_date IS NULL THEN NULL
        WHEN DATEDIFF(CURDATE(), r.review_date) <= 30 THEN '🆕 Recent Review'
        WHEN DATEDIFF(CURDATE(), r.review_date) <= 90 THEN '📅 Recent Review'
        ELSE '📜 Older Review'
    END as review_recency
FROM books b
    LEFT JOIN reviews r ON b.book_id = r.book_id
    LEFT JOIN customers c ON r.customer_id = c.customer_id;
-- Query books with reviews
SELECT title,
    author_name,
    rating,
    review_category,
    reviewer_name,
    review_recency
FROM books_with_reviews
ORDER BY rating DESC,
    title;
-- ========================================
-- 🔗 COMPLEX MULTI-TABLE JOIN VIEWS
-- ========================================
-- Example 5: Complete Order Details View
CREATE VIEW complete_order_details AS
SELECT -- Order information
    o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    -- Customer information
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email as customer_email,
    CONCAT(c.city, ', ', c.country) as customer_location,
    -- Order item details
    oi.quantity,
    oi.unit_price,
    (oi.quantity * oi.unit_price) as item_total,
    -- Book information
    b.book_id,
    b.title as book_title,
    b.author_name,
    b.genre,
    -- Author information
    a.author_id,
    a.nationality as author_nationality,
    -- Calculated fields
    ROUND(
        ((oi.quantity * oi.unit_price) / o.total_amount) * 100,
        1
    ) as percentage_of_order,
    CASE
        WHEN oi.quantity = 1 THEN '📘 Single Copy'
        WHEN oi.quantity <= 3 THEN '📚 Multiple Copies'
        ELSE '📦 Bulk Purchase'
    END as purchase_type,
    -- Order timing
    DAYNAME(o.order_date) as order_day_of_week,
    MONTHNAME(o.order_date) as order_month,
    DATEDIFF(CURDATE(), o.order_date) as days_since_order
FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN books b ON oi.book_id = b.book_id
    INNER JOIN authors a ON b.author_id = a.author_id;
-- Query complete order details
SELECT order_id,
    customer_name,
    book_title,
    author_name,
    quantity,
    item_total,
    purchase_type
FROM complete_order_details
ORDER BY order_date DESC,
    order_id,
    book_title;
-- Example 6: Author Sales Performance View
CREATE VIEW author_sales_performance AS
SELECT a.author_id,
    a.author_name,
    a.nationality,
    a.birth_year,
    -- Book catalog metrics
    COUNT(DISTINCT b.book_id) as books_in_catalog,
    GROUP_CONCAT(
        DISTINCT b.genre
        ORDER BY b.genre
    ) as genres_written,
    -- Sales metrics
    COALESCE(SUM(oi.quantity), 0) as total_books_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) as total_revenue,
    COALESCE(COUNT(DISTINCT o.order_id), 0) as orders_containing_books,
    COALESCE(COUNT(DISTINCT o.customer_id), 0) as unique_customers,
    -- Performance calculations
    CASE
        WHEN SUM(oi.quantity) IS NULL THEN 0
        ELSE ROUND(
            SUM(oi.quantity * oi.unit_price) / SUM(oi.quantity),
            2
        )
    END as average_selling_price,
    -- Performance tier
    CASE
        WHEN COALESCE(SUM(oi.quantity * oi.unit_price), 0) > 1000 THEN '🏆 Top Performer'
        WHEN COALESCE(SUM(oi.quantity * oi.unit_price), 0) > 500 THEN '⭐ Strong Performer'
        WHEN COALESCE(SUM(oi.quantity * oi.unit_price), 0) > 100 THEN '📈 Moderate Performer'
        WHEN COALESCE(SUM(oi.quantity * oi.unit_price), 0) > 0 THEN '🆕 New Seller'
        ELSE '📚 No Sales Yet'
    END as performance_tier,
    -- Customer reach
    CASE
        WHEN COUNT(DISTINCT o.customer_id) > 10 THEN '🌟 Wide Appeal'
        WHEN COUNT(DISTINCT o.customer_id) > 5 THEN '👥 Good Reach'
        WHEN COUNT(DISTINCT o.customer_id) > 0 THEN '👤 Limited Reach'
        ELSE '🎯 No Customers Yet'
    END as customer_reach
FROM authors a
    LEFT JOIN books b ON a.author_id = b.author_id
    LEFT JOIN order_items oi ON b.book_id = oi.book_id
    LEFT JOIN orders o ON oi.order_id = o.order_id
GROUP BY a.author_id,
    a.author_name,
    a.nationality,
    a.birth_year;
-- Query author performance
SELECT author_name,
    nationality,
    performance_tier,
    total_books_sold,
    total_revenue,
    customer_reach
FROM author_sales_performance
ORDER BY total_revenue DESC;
-- ========================================
-- 📊 AGGREGATED JOIN VIEWS
-- ========================================
-- Example 7: Customer Lifetime Value Analysis
CREATE VIEW customer_lifetime_analysis AS
SELECT c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    c.registration_date,
    c.city,
    c.country,
    -- Order statistics
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as lifetime_value,
    COALESCE(AVG(o.total_amount), 0) as average_order_value,
    COALESCE(MIN(o.total_amount), 0) as smallest_order,
    COALESCE(MAX(o.total_amount), 0) as largest_order,
    -- Timing analysis
    MIN(o.order_date) as first_order_date,
    MAX(o.order_date) as last_order_date,
    CASE
        WHEN COUNT(o.order_id) > 1 THEN DATEDIFF(MAX(o.order_date), MIN(o.order_date)) / (COUNT(o.order_id) - 1)
        ELSE NULL
    END as avg_days_between_orders,
    -- Customer segmentation
    CASE
        WHEN COUNT(o.order_id) = 0 THEN '👻 No Orders'
        WHEN COUNT(o.order_id) = 1 THEN '🆕 One-Time Customer'
        WHEN COUNT(o.order_id) <= 3 THEN '📈 Occasional Customer'
        WHEN COUNT(o.order_id) <= 10 THEN '👤 Regular Customer'
        ELSE '⭐ VIP Customer'
    END as customer_segment,
    CASE
        WHEN COALESCE(SUM(o.total_amount), 0) = 0 THEN '💤 No Value'
        WHEN COALESCE(SUM(o.total_amount), 0) < 50 THEN '💳 Low Value'
        WHEN COALESCE(SUM(o.total_amount), 0) < 200 THEN '💰 Medium Value'
        WHEN COALESCE(SUM(o.total_amount), 0) < 500 THEN '💎 High Value'
        ELSE '🏆 Premium Value'
    END as value_segment,
    -- Book preferences
    COUNT(DISTINCT oi.book_id) as unique_books_purchased,
    GROUP_CONCAT(
        DISTINCT b.genre
        ORDER BY b.genre
    ) as preferred_genres
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    LEFT JOIN order_items oi ON o.order_id = oi.order_id
    LEFT JOIN books b ON oi.book_id = b.book_id
GROUP BY c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.registration_date,
    c.city,
    c.country;
-- Query customer analysis
SELECT customer_name,
    customer_segment,
    value_segment,
    total_orders,
    lifetime_value,
    preferred_genres
FROM customer_lifetime_analysis
ORDER BY lifetime_value DESC;
-- Example 8: Book Performance Analytics
CREATE VIEW book_performance_analytics AS
SELECT b.book_id,
    b.title,
    b.author_name,
    b.genre,
    b.price,
    b.stock_quantity,
    -- Sales performance
    COALESCE(SUM(oi.quantity), 0) as total_copies_sold,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0) as total_revenue,
    COALESCE(COUNT(DISTINCT o.order_id), 0) as number_of_orders,
    COALESCE(COUNT(DISTINCT o.customer_id), 0) as unique_customers,
    -- Review performance
    COUNT(r.review_id) as total_reviews,
    COALESCE(AVG(r.rating), 0) as average_rating,
    COUNT(
        CASE
            WHEN r.rating >= 4 THEN 1
        END
    ) as positive_reviews,
    COUNT(
        CASE
            WHEN r.rating <= 2 THEN 1
        END
    ) as negative_reviews,
    -- Performance metrics
    CASE
        WHEN COALESCE(SUM(oi.quantity), 0) = 0 THEN 0
        ELSE ROUND(
            COALESCE(SUM(oi.quantity * oi.unit_price), 0) / SUM(oi.quantity),
            2
        )
    END as average_selling_price,
    CASE
        WHEN b.stock_quantity = 0 THEN 'N/A'
        WHEN COALESCE(SUM(oi.quantity), 0) = 0 THEN '0%'
        ELSE CONCAT(
            ROUND(
                (
                    COALESCE(SUM(oi.quantity), 0) / (COALESCE(SUM(oi.quantity), 0) + b.stock_quantity)
                ) * 100,
                1
            ),
            '%'
        )
    END as sell_through_rate,
    -- Performance categories
    CASE
        WHEN COALESCE(SUM(oi.quantity), 0) > 50 THEN '🔥 Best Seller'
        WHEN COALESCE(SUM(oi.quantity), 0) > 20 THEN '📈 Popular'
        WHEN COALESCE(SUM(oi.quantity), 0) > 5 THEN '👍 Moderate Sales'
        WHEN COALESCE(SUM(oi.quantity), 0) > 0 THEN '🆕 Some Sales'
        ELSE '📚 No Sales'
    END as sales_performance,
    CASE
        WHEN COUNT(r.review_id) = 0 THEN '📝 No Reviews'
        WHEN AVG(r.rating) >= 4.5 THEN '⭐ Excellent Reviews'
        WHEN AVG(r.rating) >= 4.0 THEN '👍 Great Reviews'
        WHEN AVG(r.rating) >= 3.0 THEN '👌 Good Reviews'
        ELSE '👎 Poor Reviews'
    END as review_performance
FROM books b
    LEFT JOIN order_items oi ON b.book_id = oi.book_id
    LEFT JOIN orders o ON oi.order_id = o.order_id
    LEFT JOIN reviews r ON b.book_id = r.book_id
GROUP BY b.book_id,
    b.title,
    b.author_name,
    b.genre,
    b.price,
    b.stock_quantity;
-- Query book performance
SELECT title,
    author_name,
    sales_performance,
    review_performance,
    total_copies_sold,
    average_rating,
    total_revenue
FROM book_performance_analytics
ORDER BY total_revenue DESC;
-- ========================================
-- 🧪 TESTING JOIN VIEWS
-- ========================================
-- Test 1: Verify join integrity
SELECT 'Books in catalog' as metric,
    COUNT(*) as count
FROM books
UNION ALL
SELECT 'Books in complete_book_info view' as metric,
    COUNT(*) as count
FROM complete_book_info;
-- Test 2: Check LEFT JOIN includes all customers
SELECT 'Total customers' as metric,
    COUNT(*) as count
FROM customers
UNION ALL
SELECT 'Customers in customers_with_orders view' as metric,
    COUNT(DISTINCT customer_id) as count
FROM customers_with_orders;
-- Test 3: Validate aggregations
SELECT author_name,
    (
        SELECT COUNT(*)
        FROM books
        WHERE author_name = aps.author_name
    ) as books_direct_count,
    books_in_catalog as books_view_count
FROM author_sales_performance aps
WHERE books_in_catalog > 0
LIMIT 5;
-- ========================================
-- ⚡ PERFORMANCE OPTIMIZATION TIPS
-- ========================================
-- Performance Analysis: Show explain plan for complex view
EXPLAIN
SELECT *
FROM complete_order_details
LIMIT 10;
-- Index recommendations for join views
SELECT 'Index Recommendations:' as info;
SELECT 'CREATE INDEX idx_books_author_id ON books(author_id);' as recommendation
UNION ALL
SELECT 'CREATE INDEX idx_orders_customer_id ON orders(customer_id);'
UNION ALL
SELECT 'CREATE INDEX idx_order_items_order_id ON order_items(order_id);'
UNION ALL
SELECT 'CREATE INDEX idx_order_items_book_id ON order_items(book_id);'
UNION ALL
SELECT 'CREATE INDEX idx_reviews_book_id ON reviews(book_id);';
-- ========================================
-- 💡 BEST PRACTICES FOR JOIN VIEWS
-- ========================================
/*
 JOIN VIEWS BEST PRACTICES:
 
 1. 🎯 PERFORMANCE OPTIMIZATION
 • Use appropriate indexes on join columns
 • Avoid unnecessary columns in SELECT
 • Consider view materialization for complex aggregations
 • Test with realistic data volumes
 • Use EXPLAIN to analyze query plans
 
 2. 🔗 JOIN STRATEGY
 • Use INNER JOIN when you need matching records only
 • Use LEFT JOIN to include all records from left table
 • Consider NULL handling in calculations
 • Be careful with many-to-many relationships
 
 3. 📊 AGGREGATION HANDLING
 • Use GROUP BY carefully with JOINs
 • Handle NULL values in aggregate functions
 • Consider COALESCE for default values
 • Test edge cases (zero counts, empty results)
 
 4. 🛠️ MAINTAINABILITY
 • Keep join logic simple and readable
 • Document complex relationships
 • Use meaningful aliases for tables
 • Break very complex views into smaller components
 
 5. 🔒 DATA INTEGRITY
 • Ensure referential integrity in underlying tables
 • Handle missing relationships gracefully
 • Validate join results against expected counts
 • Monitor for data inconsistencies
 
 6. 📈 SCALABILITY
 • Consider query performance with large datasets
 • Use appropriate WHERE clauses to filter early
 • Limit result sets when possible
 • Monitor query execution times
 */
-- ========================================
-- 🎉 CONGRATULATIONS!
-- ========================================
/*
 You've mastered Join Views! 🎊
 
 What you've learned:
 ✅ Creating views with INNER JOINs
 ✅ Using LEFT and RIGHT JOINs in views
 ✅ Complex multi-table relationships
 ✅ Aggregation in join views
 ✅ Performance optimization techniques
 ✅ Best practices for maintainable views
 
 Next Steps:
 📊 Try 05-aggregate-views.sql for advanced statistics
 🛡️ Explore 07-security-views.sql for secure multi-table views
 ⚡ Check out 08-performance-views.sql for optimization
 
 Keep joining and creating powerful views! 🔗💪
 */
-- Show our join views
SELECT table_name as view_name,
    'Join View' as type
FROM information_schema.views
WHERE table_schema = 'bookstore'
    AND table_name IN (
        'complete_book_info',
        'customer_order_summary',
        'customers_with_orders',
        'books_with_reviews',
        'complete_order_details',
        'author_sales_performance',
        'customer_lifetime_analysis',
        'book_performance_analytics'
    );