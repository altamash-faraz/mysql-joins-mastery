-- ========================================
-- 07-SECURITY-VIEWS.SQL
-- MySQL Views Mastery - Data Security & Access Control
-- ========================================
-- 🎯 LEARNING OBJECTIVES
-- By the end of this file, you'll understand:
-- • Using views for data security and access control
-- • Hiding sensitive columns through views
-- • Row-level security with views
-- • Data masking and anonymization techniques
-- • Role-based access patterns with views
-- • Audit and compliance considerations
-- ========================================
-- 📊 SETUP: Using Our Bookstore Database
-- ========================================
USE bookstore;
-- First, let's understand what sensitive data we might have
SELECT 'Potential Sensitive Data Analysis' as info;
-- Check customer table for sensitive information
DESCRIBE customers;
-- Check if we have any sensitive fields
SELECT 'Customer Table Sensitivity Analysis' as analysis,
    'email, phone, address data should be protected' as recommendation;
-- ========================================
-- 🛡️ COLUMN-LEVEL SECURITY VIEWS
-- ========================================
-- Example 1: Public Customer Directory (Hide Sensitive Data)
CREATE VIEW public_customer_directory AS
SELECT customer_id,
    first_name,
    last_name,
    city,
    country,
    registration_date,
    -- Mask email - show domain only
    CONCAT('***@', SUBSTRING_INDEX(email, '@', -1)) as email_domain,
    -- Show first letter of each name component only
    CONCAT(
        LEFT(first_name, 1),
        '***',
        ' ',
        LEFT(last_name, 1),
        '***'
    ) as masked_name,
    -- General location without specific address
    CASE
        WHEN city IS NOT NULL
        AND country IS NOT NULL THEN CONCAT(city, ', ', country)
        WHEN country IS NOT NULL THEN country
        ELSE 'Location not specified'
    END as general_location
FROM customers;
-- Query public directory
SELECT *
FROM public_customer_directory;
-- Example 2: Employee View of Customer Data (Partial Masking)
CREATE VIEW employee_customer_view AS
SELECT customer_id,
    first_name,
    last_name,
    -- Show partial email
    CONCAT(
        LEFT(email, 3),
        '***@',
        SUBSTRING_INDEX(email, '@', -1)
    ) as masked_email,
    -- Show partial phone
    CASE
        WHEN phone IS NOT NULL THEN CONCAT('***-***-', RIGHT(phone, 4))
        ELSE NULL
    END as masked_phone,
    city,
    state,
    country,
    registration_date,
    -- Show full address to employees but not street number
    CASE
        WHEN street_address IS NOT NULL THEN CONCAT(
            '[Address Protected], ',
            city,
            ', ',
            COALESCE(state, country)
        )
        ELSE CONCAT(city, ', ', COALESCE(state, country))
    END as protected_address
FROM customers;
-- Query employee view
SELECT *
FROM employee_customer_view;
-- Example 3: Book Inventory Without Sensitive Pricing
CREATE VIEW public_book_catalog AS
SELECT book_id,
    title,
    author_name,
    genre,
    publication_date,
    -- Hide exact price, show price range
    CASE
        WHEN price < 15 THEN 'Under $15'
        WHEN price < 25 THEN '$15 - $24.99'
        WHEN price < 40 THEN '$25 - $39.99'
        ELSE '$40 and above'
    END as price_range,
    -- Hide exact stock, show availability
    CASE
        WHEN stock_quantity = 0 THEN 'Out of Stock'
        WHEN stock_quantity <= 5 THEN 'Limited Availability'
        WHEN stock_quantity <= 20 THEN 'Available'
        ELSE 'In Stock'
    END as availability_status,
    -- Show general stock level without exact numbers
    CASE
        WHEN stock_quantity = 0 THEN 0
        WHEN stock_quantity <= 10 THEN 1
        WHEN stock_quantity <= 25 THEN 2
        WHEN stock_quantity <= 50 THEN 3
        ELSE 4
    END as stock_level
FROM books;
-- Query public catalog
SELECT *
FROM public_book_catalog;
-- ========================================
-- 🔐 ROW-LEVEL SECURITY VIEWS
-- ========================================
-- Example 4: Regional Manager View (Geography-based Access)
CREATE VIEW us_customers_only AS
SELECT customer_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    state,
    country,
    registration_date
FROM customers
WHERE country = 'USA';
-- Query US customers only
SELECT *
FROM us_customers_only;
-- Example 5: Recent Customers View (Time-based Access)
CREATE VIEW recent_customers AS
SELECT customer_id,
    first_name,
    last_name,
    email,
    city,
    country,
    registration_date,
    DATEDIFF(CURDATE(), registration_date) as days_since_registration
FROM customers
WHERE registration_date >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR);
-- Query recent customers
SELECT *
FROM recent_customers;
-- Example 6: High-Value Orders View (Value-based Access)
CREATE VIEW high_value_orders AS
SELECT o.order_id,
    o.order_date,
    o.total_amount,
    o.order_status,
    -- Customer information (limited for privacy)
    c.customer_id,
    CONCAT(LEFT(c.first_name, 1), '***') as masked_first_name,
    CONCAT(LEFT(c.last_name, 1), '***') as masked_last_name,
    c.city,
    c.country
FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.total_amount >= 100.00 -- Only high-value orders
ORDER BY o.total_amount DESC;
-- Query high-value orders
SELECT *
FROM high_value_orders;
-- ========================================
-- 🎭 DATA MASKING AND ANONYMIZATION
-- ========================================
-- Example 7: Anonymized Customer Analytics
CREATE VIEW anonymized_customer_analytics AS
SELECT -- Generate anonymous ID
    CONCAT(
        'CUST_',
        LPAD(
            ROW_NUMBER() OVER (
                ORDER BY customer_id
            ),
            6,
            '0'
        )
    ) as anonymous_id,
    -- Demographic data without identifiers
    CASE
        WHEN YEAR(registration_date) = YEAR(CURDATE()) THEN 'This Year'
        WHEN YEAR(registration_date) = YEAR(CURDATE()) - 1 THEN 'Last Year'
        ELSE 'Earlier'
    END as registration_period,
    -- Location grouping
    CASE
        WHEN country = 'USA' THEN 'North America'
        WHEN country IN ('Canada', 'Mexico') THEN 'North America'
        WHEN country IN ('UK', 'France', 'Germany', 'Italy', 'Spain') THEN 'Europe'
        ELSE 'Other'
    END as region,
    -- Age group of registration
    CASE
        WHEN DATEDIFF(CURDATE(), registration_date) < 30 THEN 'New (0-30 days)'
        WHEN DATEDIFF(CURDATE(), registration_date) < 90 THEN 'Recent (30-90 days)'
        WHEN DATEDIFF(CURDATE(), registration_date) < 365 THEN 'Established (3-12 months)'
        ELSE 'Long-term (1+ years)'
    END as customer_tenure,
    -- Completely anonymized data for analytics
    MD5(CONCAT(customer_id, 'secret_salt')) as analytics_hash
FROM customers;
-- Query anonymized analytics
SELECT region,
    customer_tenure,
    COUNT(*) as customer_count
FROM anonymized_customer_analytics
GROUP BY region,
    customer_tenure
ORDER BY region,
    customer_tenure;
-- Example 8: Anonymized Order Patterns
CREATE VIEW anonymized_order_patterns AS
SELECT -- Anonymous order identifier
    CONCAT('ORD_', LPAD(order_id, 8, '0')) as order_ref,
    -- Time patterns (safe to show)
    DAYNAME(order_date) as order_day,
    HOUR(order_date) as order_hour,
    MONTH(order_date) as order_month,
    YEAR(order_date) as order_year,
    -- Value ranges instead of exact amounts
    CASE
        WHEN total_amount < 25 THEN 'Low ($0-$24.99)'
        WHEN total_amount < 50 THEN 'Medium ($25-$49.99)'
        WHEN total_amount < 100 THEN 'High ($50-$99.99)'
        ELSE 'Premium ($100+)'
    END as value_tier,
    -- Geographic region (anonymized)
    CASE
        WHEN c.country = 'USA'
        AND c.state IN ('CA', 'WA', 'OR') THEN 'West Coast'
        WHEN c.country = 'USA'
        AND c.state IN ('NY', 'NJ', 'CT', 'MA') THEN 'Northeast'
        WHEN c.country = 'USA'
        AND c.state IN ('TX', 'FL', 'GA') THEN 'South'
        WHEN c.country = 'USA' THEN 'Other US'
        ELSE 'International'
    END as geographic_segment,
    order_status
FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id;
-- Query anonymized patterns
SELECT geographic_segment,
    value_tier,
    COUNT(*) as order_count
FROM anonymized_order_patterns
GROUP BY geographic_segment,
    value_tier
ORDER BY geographic_segment,
    value_tier;
-- ========================================
-- 👤 ROLE-BASED ACCESS VIEWS
-- ========================================
-- Example 9: Sales Team View (Limited Customer Data)
CREATE VIEW sales_team_customer_view AS
SELECT customer_id,
    first_name,
    last_name,
    -- Show business email only
    CASE
        WHEN email LIKE '%@%.com'
        OR email LIKE '%@%.org' THEN email
        ELSE 'Personal Email (Protected)'
    END as contact_email,
    city,
    state,
    country,
    registration_date,
    -- Sales-relevant metrics
    (
        SELECT COUNT(*)
        FROM orders
        WHERE customer_id = c.customer_id
    ) as total_orders,
    (
        SELECT COALESCE(SUM(total_amount), 0)
        FROM orders
        WHERE customer_id = c.customer_id
    ) as lifetime_value,
    (
        SELECT MAX(order_date)
        FROM orders
        WHERE customer_id = c.customer_id
    ) as last_order_date,
    -- Lead scoring
    CASE
        WHEN (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 200 THEN 'Hot Lead'
        WHEN (
            SELECT COALESCE(SUM(total_amount), 0)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 100 THEN 'Warm Lead'
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 0 THEN 'Active Customer'
        ELSE 'Prospect'
    END as lead_status
FROM customers c;
-- Query sales view
SELECT first_name,
    last_name,
    lead_status,
    lifetime_value,
    total_orders
FROM sales_team_customer_view
ORDER BY lifetime_value DESC;
-- Example 10: Customer Service View (Support-focused Data)
CREATE VIEW customer_service_view AS
SELECT c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    -- Support contact information
    CASE
        WHEN c.phone IS NOT NULL THEN CONCAT('***-', RIGHT(c.phone, 7))
        ELSE 'No phone on file'
    END as contact_phone,
    c.city,
    c.country,
    c.registration_date,
    -- Recent order information for support
    (
        SELECT COUNT(*)
        FROM orders
        WHERE customer_id = c.customer_id
            AND order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    ) as recent_orders,
    (
        SELECT order_status
        FROM orders
        WHERE customer_id = c.customer_id
        ORDER BY order_date DESC
        LIMIT 1
    ) as last_order_status,
    (
        SELECT order_date
        FROM orders
        WHERE customer_id = c.customer_id
        ORDER BY order_date DESC
        LIMIT 1
    ) as last_order_date,
    -- Support priority
    CASE
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 10 THEN 'VIP Customer'
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 5 THEN 'Regular Customer'
        WHEN (
            SELECT COUNT(*)
            FROM orders
            WHERE customer_id = c.customer_id
        ) > 0 THEN 'Occasional Customer'
        ELSE 'New Customer'
    END as support_priority
FROM customers c;
-- Query customer service view
SELECT first_name,
    last_name,
    support_priority,
    recent_orders,
    last_order_status
FROM customer_service_view
ORDER BY support_priority DESC,
    last_order_date DESC;
-- ========================================
-- 📊 AUDIT AND COMPLIANCE VIEWS
-- ========================================
-- Example 11: Data Access Audit View
CREATE VIEW data_access_audit AS
SELECT 'customer_data' as data_type,
    customer_id as record_id,
    CONCAT(first_name, ' ', last_name) as record_description,
    'PII' as sensitivity_level,
    registration_date as created_date,
    -- Compliance flags
    CASE
        WHEN country IN ('USA', 'Canada') THEN 'CCPA/PIPEDA'
        WHEN country IN ('UK', 'France', 'Germany', 'Italy', 'Spain') THEN 'GDPR'
        ELSE 'Standard Privacy'
    END as compliance_framework,
    -- Data retention recommendations
    CASE
        WHEN DATEDIFF(CURDATE(), registration_date) > 2555 THEN 'Review for Retention' -- 7 years
        WHEN DATEDIFF(CURDATE(), registration_date) > 1825 THEN 'Long-term Storage' -- 5 years
        ELSE 'Active Retention'
    END as retention_status
FROM customers
UNION ALL
SELECT 'order_data' as data_type,
    order_id as record_id,
    CONCAT('Order #', order_id, ' - $', total_amount) as record_description,
    'Financial' as sensitivity_level,
    order_date as created_date,
    CASE
        WHEN c.country IN ('USA', 'Canada') THEN 'CCPA/PIPEDA'
        WHEN c.country IN ('UK', 'France', 'Germany', 'Italy', 'Spain') THEN 'GDPR'
        ELSE 'Standard Privacy'
    END as compliance_framework,
    CASE
        WHEN DATEDIFF(CURDATE(), order_date) > 2555 THEN 'Review for Retention'
        WHEN DATEDIFF(CURDATE(), order_date) > 1825 THEN 'Long-term Storage'
        ELSE 'Active Retention'
    END as retention_status
FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id;
-- Query audit information
SELECT data_type,
    sensitivity_level,
    compliance_framework,
    COUNT(*) as record_count
FROM data_access_audit
GROUP BY data_type,
    sensitivity_level,
    compliance_framework;
-- Example 12: Privacy Compliance Summary
CREATE VIEW privacy_compliance_summary AS
SELECT 'Personal Data Inventory' as report_section,
    -- Customer data summary
    (
        SELECT COUNT(*)
        FROM customers
    ) as total_customer_records,
    (
        SELECT COUNT(*)
        FROM customers
        WHERE email IS NOT NULL
    ) as email_addresses,
    (
        SELECT COUNT(*)
        FROM customers
        WHERE phone IS NOT NULL
    ) as phone_numbers,
    (
        SELECT COUNT(*)
        FROM customers
        WHERE street_address IS NOT NULL
    ) as physical_addresses,
    -- Geographic distribution for compliance
    (
        SELECT COUNT(*)
        FROM customers
        WHERE country IN ('UK', 'France', 'Germany', 'Italy', 'Spain')
    ) as gdpr_subjects,
    (
        SELECT COUNT(*)
        FROM customers
        WHERE country IN ('USA', 'Canada')
    ) as ccpa_pipeda_subjects,
    -- Data age analysis
    (
        SELECT COUNT(*)
        FROM customers
        WHERE DATEDIFF(CURDATE(), registration_date) > 2555
    ) as records_over_7_years,
    (
        SELECT COUNT(*)
        FROM orders
        WHERE DATEDIFF(CURDATE(), order_date) > 2555
    ) as orders_over_7_years,
    -- Recent activity
    (
        SELECT COUNT(*)
        FROM customers
        WHERE registration_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    ) as new_customers_30_days,
    (
        SELECT COUNT(*)
        FROM orders
        WHERE order_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
    ) as new_orders_30_days;
-- Query compliance summary
SELECT *
FROM privacy_compliance_summary;
-- ========================================
-- 🧪 TESTING SECURITY VIEWS
-- ========================================
-- Test 1: Verify data masking
SELECT 'Original vs Masked Email Test' as test,
    c.email as original_email,
    pcd.email_domain as masked_email
FROM customers c
    JOIN public_customer_directory pcd ON c.customer_id = pcd.customer_id
LIMIT 5;
-- Test 2: Check row-level filtering
SELECT 'Row-level Security Test' as test,
    (
        SELECT COUNT(*)
        FROM customers
    ) as all_customers,
    (
        SELECT COUNT(*)
        FROM us_customers_only
    ) as us_customers_only,
    (
        SELECT COUNT(*)
        FROM recent_customers
    ) as recent_customers_only;
-- Test 3: Validate anonymization
SELECT 'Anonymization Test' as test,
    COUNT(DISTINCT analytics_hash) as unique_hashes,
    COUNT(*) as total_records
FROM anonymized_customer_analytics;
-- ========================================
-- 🔒 ADVANCED SECURITY PATTERNS
-- ========================================
-- Example 13: Time-based Access Control
CREATE VIEW business_hours_orders AS
SELECT order_id,
    order_date,
    total_amount,
    order_status,
    'Business hours access only' as access_note
FROM orders
WHERE HOUR(NOW()) BETWEEN 9 AND 17 -- Only accessible during business hours
    AND DAYOFWEEK(NOW()) BETWEEN 2 AND 6;
-- Monday to Friday
-- Example 14: Dynamic Data Masking Based on User Context
-- Note: This would typically use session variables or stored procedures
CREATE VIEW context_sensitive_customer_data AS
SELECT customer_id,
    first_name,
    last_name,
    -- Mask data based on simulated user role
    CASE
        WHEN @user_role = 'admin' THEN email
        WHEN @user_role = 'employee' THEN CONCAT(
            LEFT(email, 3),
            '***@',
            SUBSTRING_INDEX(email, '@', -1)
        )
        ELSE 'Access Denied'
    END as email_display,
    CASE
        WHEN @user_role = 'admin' THEN phone
        WHEN @user_role = 'employee' THEN CONCAT('***-***-', RIGHT(phone, 4))
        ELSE 'Access Denied'
    END as phone_display,
    city,
    country
FROM customers;
-- ========================================
-- 💡 SECURITY BEST PRACTICES
-- ========================================
/*
 SECURITY VIEWS BEST PRACTICES:
 
 1. 🛡️ DATA CLASSIFICATION
 • Identify sensitive data types (PII, financial, health)
 • Classify data by sensitivity level
 • Apply appropriate protection measures
 • Document data handling requirements
 
 2. 🔐 ACCESS CONTROL PRINCIPLES
 • Principle of least privilege
 • Role-based access control
 • Time-based access restrictions
 • Geographic access limitations
 
 3. 🎭 DATA MASKING STRATEGIES
 • Static masking for non-production environments
 • Dynamic masking for production access
 • Consistent masking across related fields
 • Preserve data relationships when possible
 
 4. 📊 AUDIT AND COMPLIANCE
 • Track data access patterns
 • Log sensitive data usage
 • Regular compliance reviews
 • Data retention policies
 
 5. 🔒 SECURITY LAYERS
 • Database-level security
 • Application-level security
 • Network-level security
 • Physical security measures
 
 6. 🧪 TESTING AND VALIDATION
 • Regular security testing
 • Penetration testing
 • Data leakage detection
 • Access control verification
 */
-- ========================================
-- 🎉 CONGRATULATIONS!
-- ========================================
/*
 You've mastered Security Views! 🛡️
 
 What you've learned:
 ✅ Column-level data protection
 ✅ Row-level security implementation
 ✅ Data masking and anonymization
 ✅ Role-based access patterns
 ✅ Audit and compliance views
 ✅ Advanced security techniques
 
 Next Steps:
 ⚡ Try 08-performance-views.sql for optimization
 🔄 Explore 09-dynamic-views.sql for flexible access
 🎯 Check out best practices documentation
 
 Keep your data secure and compliant! 🔒💪
 */
-- Show our security views
SELECT table_name as view_name,
    'Security View' as type
FROM information_schema.views
WHERE table_schema = 'bookstore'
    AND table_name IN (
        'public_customer_directory',
        'employee_customer_view',
        'public_book_catalog',
        'us_customers_only',
        'recent_customers',
        'high_value_orders',
        'anonymized_customer_analytics',
        'sales_team_customer_view',
        'customer_service_view',
        'data_access_audit',
        'privacy_compliance_summary'
    );