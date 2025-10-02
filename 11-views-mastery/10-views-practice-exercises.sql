-- ========================================
-- 10-VIEWS-PRACTICE-EXERCISES.SQL
-- MySQL Views Mastery - Comprehensive Practice
-- ========================================
-- 🎯 LEARNING OBJECTIVES
-- By the end of this file, you'll have practiced:
-- • Creating various types of views
-- • Solving real-world business problems with views
-- • Combining multiple view concepts
-- • Optimizing view performance
-- • Implementing security through views
-- ========================================
-- 📊 SETUP: Using Our Bookstore Database
-- ========================================
USE bookstore;
-- ========================================
-- 🎓 BEGINNER LEVEL EXERCISES
-- ========================================
-- Exercise 1: Simple Customer Summary
-- Create a view that shows customer names, email, and location
-- Requirements:
-- • Combine first_name and last_name into full_name
-- • Show email and city
-- • Only show customers from USA
-- • Order by last name
-- YOUR SOLUTION:
CREATE VIEW exercise_1_customer_summary AS
SELECT customer_id,
    CONCAT(first_name, ' ', last_name) as full_name,
    email,
    city,
    state
FROM customers
WHERE country = 'USA'
ORDER BY last_name;
-- Test your solution:
SELECT *
FROM exercise_1_customer_summary;
-- Exercise 2: Available Books View
-- Create a view for books that are currently available
-- Requirements:
-- • Show book title, author, price, and stock
-- • Only include books with stock > 0
-- • Add a formatted price column (e.g., "$19.99")
-- • Add stock status: "High Stock" (>20), "Medium Stock" (6-20), "Low Stock" (1-5)
-- YOUR SOLUTION:
CREATE VIEW exercise_2_available_books AS
SELECT book_id,
    title,
    author_name,
    price,
    CONCAT('$', FORMAT(price, 2)) as formatted_price,
    stock_quantity,
    CASE
        WHEN stock_quantity > 20 THEN 'High Stock'
        WHEN stock_quantity BETWEEN 6 AND 20 THEN 'Medium Stock'
        WHEN stock_quantity BETWEEN 1 AND 5 THEN 'Low Stock'
    END as stock_status
FROM books
WHERE stock_quantity > 0;
-- Test your solution:
SELECT *
FROM exercise_2_available_books;
-- Exercise 3: Author Information View
-- Create a view showing author details with calculated age
-- Requirements:
-- • Show author name, nationality, birth year
-- • Calculate current age (use YEAR(CURDATE()) - birth_year)
-- • Only show authors born after 1950
-- • Add an age group: "Young" (<40), "Mid-career" (40-60), "Senior" (>60)
-- YOUR SOLUTION:
CREATE VIEW exercise_3_author_info AS
SELECT author_id,
    author_name,
    nationality,
    birth_year,
    YEAR(CURDATE()) - birth_year as current_age,
    CASE
        WHEN YEAR(CURDATE()) - birth_year < 40 THEN 'Young'
        WHEN YEAR(CURDATE()) - birth_year BETWEEN 40 AND 60 THEN 'Mid-career'
        WHEN YEAR(CURDATE()) - birth_year > 60 THEN 'Senior'
    END as age_group
FROM authors
WHERE birth_year > 1950;
-- Test your solution:
SELECT *
FROM exercise_3_author_info;
-- ========================================
-- 🚀 INTERMEDIATE LEVEL EXERCISES
-- ========================================
-- Exercise 4: Customer Purchase History View
-- Create a view joining customers and orders
-- Requirements:
-- • Show customer name, email, order date, total amount
-- • Include order status with friendly names
-- • Calculate days since order
-- • Only include orders from the last 2 years
-- YOUR SOLUTION:
CREATE VIEW exercise_4_customer_purchases AS
SELECT c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    o.order_id,
    o.order_date,
    o.total_amount,
    CASE
        WHEN o.order_status = 'pending' THEN '⏳ Processing'
        WHEN o.order_status = 'shipped' THEN '🚚 Shipped'
        WHEN o.order_status = 'delivered' THEN '✅ Delivered'
        WHEN o.order_status = 'cancelled' THEN '❌ Cancelled'
        ELSE o.order_status
    END as status_display,
    DATEDIFF(CURDATE(), o.order_date) as days_since_order
FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 2 YEAR);
-- Test your solution:
SELECT *
FROM exercise_4_customer_purchases
ORDER BY order_date DESC;
-- Exercise 5: Book Sales Performance View
-- Create a view showing book sales statistics
-- Requirements:
-- • Join books, order_items, and orders
-- • Show book title, author, total copies sold, total revenue
-- • Calculate average selling price
-- • Only include books that have been sold
-- • Add performance tier based on total revenue
-- YOUR SOLUTION:
CREATE VIEW exercise_5_book_sales_performance AS
SELECT b.book_id,
    b.title,
    b.author_name,
    SUM(oi.quantity) as total_copies_sold,
    SUM(oi.quantity * oi.unit_price) as total_revenue,
    ROUND(
        SUM(oi.quantity * oi.unit_price) / SUM(oi.quantity),
        2
    ) as avg_selling_price,
    CASE
        WHEN SUM(oi.quantity * oi.unit_price) > 500 THEN '🏆 Top Performer'
        WHEN SUM(oi.quantity * oi.unit_price) > 200 THEN '⭐ Good Performer'
        WHEN SUM(oi.quantity * oi.unit_price) > 50 THEN '📈 Moderate Performer'
        ELSE '🆕 Light Sales'
    END as performance_tier
FROM books b
    INNER JOIN order_items oi ON b.book_id = oi.book_id
    INNER JOIN orders o ON oi.order_id = o.order_id
GROUP BY b.book_id,
    b.title,
    b.author_name
HAVING SUM(oi.quantity) > 0;
-- Test your solution:
SELECT *
FROM exercise_5_book_sales_performance
ORDER BY total_revenue DESC;
-- Exercise 6: Monthly Sales Dashboard View
-- Create a view for sales analytics by month
-- Requirements:
-- • Group orders by year and month
-- • Show total orders, total revenue, average order value
-- • Calculate month-over-month growth percentage
-- • Format the period as "YYYY-MM"
-- YOUR SOLUTION:
CREATE VIEW exercise_6_monthly_sales_dashboard AS
SELECT DATE_FORMAT(order_date, '%Y-%m') as sales_period,
    YEAR(order_date) as sales_year,
    MONTH(order_date) as sales_month,
    MONTHNAME(order_date) as month_name,
    COUNT(*) as total_orders,
    SUM(total_amount) as total_revenue,
    ROUND(AVG(total_amount), 2) as avg_order_value,
    COUNT(DISTINCT customer_id) as unique_customers,
    -- Performance indicators
    CASE
        WHEN SUM(total_amount) > 2000 THEN '🔥 Excellent Month'
        WHEN SUM(total_amount) > 1000 THEN '📈 Good Month'
        WHEN SUM(total_amount) > 500 THEN '👍 Average Month'
        ELSE '📉 Slow Month'
    END as performance_indicator
FROM orders
WHERE order_status != 'cancelled'
GROUP BY YEAR(order_date),
    MONTH(order_date)
ORDER BY sales_year DESC,
    sales_month DESC;
-- Test your solution:
SELECT *
FROM exercise_6_monthly_sales_dashboard;
-- ========================================
-- 🔴 ADVANCED LEVEL EXERCISES
-- ========================================
-- Exercise 7: Customer Segmentation Analysis View
-- Create a comprehensive customer segmentation view
-- Requirements:
-- • Calculate customer lifetime value, total orders, average order value
-- • Segment customers by value: VIP (>$300), Regular ($100-300), Occasional (<$100)
-- • Segment by frequency: Frequent (>5 orders), Regular (2-5), Infrequent (1)
-- • Include recency: Recent (<30 days), Active (<90 days), Inactive (>90 days)
-- • Calculate customer score (combination of value and frequency)
-- YOUR SOLUTION:
CREATE VIEW exercise_7_customer_segmentation AS
SELECT c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    c.registration_date,
    -- Customer metrics
    COUNT(o.order_id) as total_orders,
    COALESCE(SUM(o.total_amount), 0) as lifetime_value,
    COALESCE(ROUND(AVG(o.total_amount), 2), 0) as avg_order_value,
    MAX(o.order_date) as last_order_date,
    DATEDIFF(CURDATE(), MAX(o.order_date)) as days_since_last_order,
    -- Value segmentation
    CASE
        WHEN COALESCE(SUM(o.total_amount), 0) > 300 THEN 'VIP'
        WHEN COALESCE(SUM(o.total_amount), 0) >= 100 THEN 'Regular'
        WHEN COALESCE(SUM(o.total_amount), 0) > 0 THEN 'Occasional'
        ELSE 'No Purchases'
    END as value_segment,
    -- Frequency segmentation
    CASE
        WHEN COUNT(o.order_id) > 5 THEN 'Frequent'
        WHEN COUNT(o.order_id) BETWEEN 2 AND 5 THEN 'Regular'
        WHEN COUNT(o.order_id) = 1 THEN 'Infrequent'
        ELSE 'No Orders'
    END as frequency_segment,
    -- Recency segmentation
    CASE
        WHEN MAX(o.order_date) IS NULL THEN 'Never Ordered'
        WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) <= 30 THEN 'Recent'
        WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) <= 90 THEN 'Active'
        ELSE 'Inactive'
    END as recency_segment,
    -- Customer score (1-10 scale)
    LEAST(
        10,
        GREATEST(
            1,
            ROUND(
                (COALESCE(SUM(o.total_amount), 0) / 100) * 0.5 + COUNT(o.order_id) * 1.5 + CASE
                    WHEN MAX(o.order_date) IS NULL THEN 0
                    WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) <= 30 THEN 3
                    WHEN DATEDIFF(CURDATE(), MAX(o.order_date)) <= 90 THEN 2
                    ELSE 1
                END
            )
        )
    ) as customer_score
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.registration_date;
-- Test your solution:
SELECT customer_name,
    value_segment,
    frequency_segment,
    recency_segment,
    customer_score,
    lifetime_value
FROM exercise_7_customer_segmentation
ORDER BY customer_score DESC,
    lifetime_value DESC;
-- Exercise 8: Inventory Management Dashboard View
-- Create a comprehensive inventory management view
-- Requirements:
-- • Show current stock, reorder points, stock value
-- • Calculate stock turnover rate (sales/average stock)
-- • Identify fast-moving, slow-moving, and dead stock
-- • Include supplier lead time and safety stock calculations
-- • Add automated reorder recommendations
-- YOUR SOLUTION:
CREATE VIEW exercise_8_inventory_management AS
SELECT b.book_id,
    b.title,
    b.author_name,
    b.genre,
    b.price,
    b.stock_quantity as current_stock,
    -- Sales velocity (last 90 days)
    COALESCE(sales.total_sold_90_days, 0) as sold_last_90_days,
    ROUND(COALESCE(sales.total_sold_90_days, 0) / 90, 2) as daily_sales_rate,
    -- Stock calculations
    ROUND(b.price * b.stock_quantity, 2) as stock_value,
    -- Reorder calculations
    CASE
        WHEN COALESCE(sales.total_sold_90_days, 0) = 0 THEN 10 -- Default for no sales
        ELSE GREATEST(
            5,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 14,
                0
            )
        ) -- 14 days supply
    END as reorder_point,
    CASE
        WHEN COALESCE(sales.total_sold_90_days, 0) = 0 THEN 25 -- Default order quantity
        ELSE GREATEST(
            10,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 30,
                0
            )
        ) -- 30 days supply
    END as recommended_order_qty,
    -- Stock classification
    CASE
        WHEN b.stock_quantity = 0 THEN '🔴 Out of Stock'
        WHEN b.stock_quantity <= GREATEST(
            5,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 14,
                0
            )
        ) THEN '🟡 Reorder Now'
        WHEN b.stock_quantity <= GREATEST(
            10,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 21,
                0
            )
        ) THEN '🟠 Monitor Stock'
        WHEN COALESCE(sales.total_sold_90_days, 0) = 0
        AND b.stock_quantity > 50 THEN '⚫ Dead Stock'
        WHEN COALESCE(sales.total_sold_90_days, 0) / 90 > 1 THEN '🟢 Fast Moving'
        WHEN COALESCE(sales.total_sold_90_days, 0) / 90 > 0.2 THEN '🔵 Normal Moving'
        ELSE '🟣 Slow Moving'
    END as stock_status,
    -- Days of supply remaining
    CASE
        WHEN COALESCE(sales.total_sold_90_days, 0) = 0 THEN 999
        ELSE ROUND(
            b.stock_quantity / (COALESCE(sales.total_sold_90_days, 0) / 90),
            0
        )
    END as days_supply_remaining,
    -- Priority level
    CASE
        WHEN b.stock_quantity = 0 THEN 1
        WHEN b.stock_quantity <= GREATEST(
            5,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 14,
                0
            )
        ) THEN 2
        WHEN b.stock_quantity <= GREATEST(
            10,
            ROUND(
                COALESCE(sales.total_sold_90_days, 0) / 90 * 21,
                0
            )
        ) THEN 3
        WHEN COALESCE(sales.total_sold_90_days, 0) = 0
        AND b.stock_quantity > 50 THEN 5
        ELSE 4
    END as priority_level
FROM books b
    LEFT JOIN (
        SELECT oi.book_id,
            SUM(oi.quantity) as total_sold_90_days
        FROM order_items oi
            INNER JOIN orders o ON oi.order_id = o.order_id
        WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
            AND o.order_status != 'cancelled'
        GROUP BY oi.book_id
    ) sales ON b.book_id = sales.book_id;
-- Test your solution:
SELECT title,
    stock_status,
    current_stock,
    days_supply_remaining,
    recommended_order_qty,
    stock_value
FROM exercise_8_inventory_management
ORDER BY priority_level,
    days_supply_remaining;
-- Exercise 9: Financial Performance Dashboard View
-- Create a comprehensive financial analysis view
-- Requirements:
-- • Show revenue, costs, and profit margins by book/author/genre
-- • Include year-over-year growth calculations
-- • Calculate contribution margins and break-even analysis
-- • Add financial health indicators and recommendations
-- YOUR SOLUTION:
CREATE VIEW exercise_9_financial_performance AS
SELECT b.book_id,
    b.title,
    b.author_name,
    b.genre,
    b.price as current_price,
    -- Sales data
    COALESCE(sales.total_quantity_sold, 0) as total_units_sold,
    COALESCE(sales.total_revenue, 0) as total_revenue,
    COALESCE(sales.avg_selling_price, 0) as avg_selling_price,
    -- Cost analysis (assuming 40% cost of goods)
    ROUND(COALESCE(sales.total_revenue, 0) * 0.4, 2) as estimated_cogs,
    ROUND(COALESCE(sales.total_revenue, 0) * 0.6, 2) as gross_profit,
    ROUND(
        (COALESCE(sales.total_revenue, 0) * 0.6) / NULLIF(sales.total_revenue, 0) * 100,
        1
    ) as gross_margin_percent,
    -- Inventory value
    ROUND(b.price * b.stock_quantity, 2) as inventory_value,
    ROUND(b.price * b.stock_quantity * 0.4, 2) as inventory_cost,
    -- Performance metrics
    CASE
        WHEN COALESCE(sales.total_revenue, 0) > 1000 THEN '🏆 High Performer'
        WHEN COALESCE(sales.total_revenue, 0) > 500 THEN '⭐ Good Performer'
        WHEN COALESCE(sales.total_revenue, 0) > 100 THEN '📈 Moderate Performer'
        WHEN COALESCE(sales.total_revenue, 0) > 0 THEN '🆕 Light Performer'
        ELSE '📚 No Sales'
    END as revenue_tier,
    -- Profitability analysis
    CASE
        WHEN COALESCE(sales.total_revenue, 0) * 0.6 > 200 THEN '💰 Highly Profitable'
        WHEN COALESCE(sales.total_revenue, 0) * 0.6 > 50 THEN '💳 Profitable'
        WHEN COALESCE(sales.total_revenue, 0) * 0.6 > 0 THEN '💸 Marginally Profitable'
        ELSE '❌ No Profit'
    END as profitability_status,
    -- ROI on inventory
    CASE
        WHEN b.stock_quantity > 0
        AND COALESCE(sales.total_revenue, 0) > 0 THEN ROUND(
            (COALESCE(sales.total_revenue, 0) * 0.6) / (b.price * b.stock_quantity * 0.4) * 100,
            1
        )
        ELSE 0
    END as inventory_roi_percent,
    -- Financial health score (1-10)
    LEAST(
        10,
        GREATEST(
            1,
            ROUND(
                (COALESCE(sales.total_revenue, 0) / 100) * 0.3 + (COALESCE(sales.total_revenue, 0) * 0.6 / 100) * 0.4 + (
                    CASE
                        WHEN b.stock_quantity > 0 THEN LEAST(
                            5,
                            COALESCE(sales.total_quantity_sold, 0) / b.stock_quantity * 10
                        )
                        ELSE 0
                    END
                ) * 0.3
            )
        )
    ) as financial_health_score
FROM books b
    LEFT JOIN (
        SELECT oi.book_id,
            SUM(oi.quantity) as total_quantity_sold,
            SUM(oi.quantity * oi.unit_price) as total_revenue,
            ROUND(AVG(oi.unit_price), 2) as avg_selling_price
        FROM order_items oi
            INNER JOIN orders o ON oi.order_id = o.order_id
        WHERE o.order_status != 'cancelled'
        GROUP BY oi.book_id
    ) sales ON b.book_id = sales.book_id;
-- Test your solution:
SELECT title,
    author_name,
    revenue_tier,
    profitability_status,
    total_revenue,
    gross_profit,
    financial_health_score
FROM exercise_9_financial_performance
ORDER BY financial_health_score DESC,
    total_revenue DESC;
-- ========================================
-- 🔒 SECURITY EXERCISE
-- ========================================
-- Exercise 10: Create a Customer Privacy View
-- Create a view that protects customer privacy while allowing analytics
-- Requirements:
-- • Mask email addresses (show only domain)
-- • Hide exact addresses (show only city/country)
-- • Anonymize phone numbers
-- • Create customer segments without exposing personal data
-- • Enable analytics while maintaining privacy
-- YOUR SOLUTION:
CREATE VIEW exercise_10_customer_privacy AS
SELECT -- Anonymous identifier
    CONCAT('CUST_', LPAD(customer_id, 6, '0')) as customer_ref,
    -- Masked personal information
    CONCAT(LEFT(first_name, 1), '***') as masked_first_name,
    CONCAT(LEFT(last_name, 1), '***') as masked_last_name,
    SUBSTRING_INDEX(email, '@', -1) as email_domain,
    -- Geographic information (safe for analytics)
    city,
    state,
    country,
    CASE
        WHEN country = 'USA' THEN 'North America'
        WHEN country IN ('UK', 'France', 'Germany', 'Italy', 'Spain') THEN 'Europe'
        ELSE 'Other'
    END as region,
    -- Temporal information
    YEAR(registration_date) as registration_year,
    QUARTER(registration_date) as registration_quarter,
    -- Customer behavior segments (no personal data)
    (
        SELECT COUNT(*)
        FROM orders
        WHERE customer_id = c.customer_id
    ) as order_count_segment,
    (
        SELECT COALESCE(SUM(total_amount), 0)
        FROM orders
        WHERE customer_id = c.customer_id
    ) as value_segment,
    -- Analytics-friendly categorization
    CASE
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) = 0 THEN 'No Purchases'
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) = 1 THEN 'Single Purchase'
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) <= 5 THEN 'Regular Customer'
        ELSE 'Frequent Customer'
    END as customer_type,
    CASE
        WHEN (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM orders
            WHERE customer_id = c.customer_id
        ) = 0 THEN 'No Value'
        WHEN (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM orders
            WHERE customer_id = c.customer_id
        ) < 100 THEN 'Low Value'
        WHEN (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM orders
            WHERE customer_id = c.customer_id
        ) < 300 THEN 'Medium Value'
        ELSE 'High Value'
    END as value_tier
FROM customers c;
-- Test your solution:
SELECT customer_ref,
    region,
    customer_type,
    value_tier,
    registration_year,
    email_domain
FROM exercise_10_customer_privacy
ORDER BY value_tier DESC,
    customer_type;
-- ========================================
-- 🧪 TESTING AND VALIDATION
-- ========================================
-- Test all your exercise views
SELECT 'Testing Exercise Views' as status;
-- View 1: Customer Summary
SELECT 'Exercise 1 - Customer Summary' as test,
    COUNT(*) as record_count
FROM exercise_1_customer_summary;
-- View 2: Available Books
SELECT 'Exercise 2 - Available Books' as test,
    COUNT(*) as record_count
FROM exercise_2_available_books;
-- View 3: Author Info
SELECT 'Exercise 3 - Author Info' as test,
    COUNT(*) as record_count
FROM exercise_3_author_info;
-- View 4: Customer Purchases
SELECT 'Exercise 4 - Customer Purchases' as test,
    COUNT(*) as record_count
FROM exercise_4_customer_purchases;
-- View 5: Book Sales Performance
SELECT 'Exercise 5 - Book Sales Performance' as test,
    COUNT(*) as record_count
FROM exercise_5_book_sales_performance;
-- View 6: Monthly Sales Dashboard
SELECT 'Exercise 6 - Monthly Sales Dashboard' as test,
    COUNT(*) as record_count
FROM exercise_6_monthly_sales_dashboard;
-- View 7: Customer Segmentation
SELECT 'Exercise 7 - Customer Segmentation' as test,
    COUNT(*) as record_count
FROM exercise_7_customer_segmentation;
-- View 8: Inventory Management
SELECT 'Exercise 8 - Inventory Management' as test,
    COUNT(*) as record_count
FROM exercise_8_inventory_management;
-- View 9: Financial Performance
SELECT 'Exercise 9 - Financial Performance' as test,
    COUNT(*) as record_count
FROM exercise_9_financial_performance;
-- View 10: Customer Privacy
SELECT 'Exercise 10 - Customer Privacy' as test,
    COUNT(*) as record_count
FROM exercise_10_customer_privacy;
-- ========================================
-- 🏆 BONUS CHALLENGES
-- ========================================
-- Bonus Challenge 1: Create a Real-time Dashboard View
-- Combine multiple metrics into a single dashboard view
-- Include: current sales, inventory alerts, customer metrics, performance indicators
-- Bonus Challenge 2: Create a Predictive Analytics View
-- Use historical data to predict future trends
-- Include: sales forecasting, stock predictions, customer churn indicators
-- Bonus Challenge 3: Create a Multi-tenant Security View
-- Design views that could work in a multi-tenant environment
-- Include: tenant isolation, role-based access, data segregation
-- ========================================
-- 📊 EXERCISE SOLUTIONS REVIEW
-- ========================================
/*
 EXERCISE REVIEW AND LEARNING POINTS:
 
 🎯 BEGINNER EXERCISES (1-3):
 ✅ Basic view creation with filtering
 ✅ String concatenation and formatting
 ✅ Conditional logic with CASE statements
 ✅ Simple calculations and data transformation
 
 🚀 INTERMEDIATE EXERCISES (4-6):
 ✅ Multi-table joins in views
 ✅ Aggregation and grouping
 ✅ Date calculations and formatting
 ✅ Performance metrics and business logic
 
 🔴 ADVANCED EXERCISES (7-9):
 ✅ Complex business analytics
 ✅ Customer segmentation strategies
 ✅ Inventory management algorithms
 ✅ Financial analysis and ROI calculations
 
 🔒 SECURITY EXERCISE (10):
 ✅ Data privacy and masking
 ✅ Analytics without personal data exposure
 ✅ Compliance-friendly data presentation
 ✅ Anonymous customer analysis
 
 KEY TAKEAWAYS:
 • Views can solve complex business problems
 • Proper segmentation drives business insights
 • Security and privacy must be built-in
 • Performance considerations are crucial
 • Documentation and testing are essential
 */
-- ========================================
-- 🎉 CONGRATULATIONS!
-- ========================================
/*
 You've completed the Views Practice Exercises! 🎊
 
 Skills You've Mastered:
 ✅ Creating views for various business needs
 ✅ Implementing complex business logic
 ✅ Solving real-world data problems
 ✅ Balancing functionality with security
 ✅ Building maintainable view architectures
 ✅ Testing and validating view results
 
 You're now ready to:
 🏢 Implement views in production environments
 📊 Design data architectures using views
 🔒 Create secure, compliant data access layers
 ⚡ Optimize view performance for scale
 🎯 Solve complex business problems with SQL
 
 Great job mastering MySQL Views! 💪📊
 */
-- Final summary of all exercise views
SELECT table_name as view_name,
    'Practice Exercise View' as type
FROM information_schema.views
WHERE table_schema = 'bookstore'
    AND table_name LIKE 'exercise_%'
ORDER BY table_name;