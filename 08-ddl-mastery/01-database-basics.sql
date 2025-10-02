-- ===============================================
-- MySQL DDL Basics - Database and Table Creation
-- ===============================================
-- Learn the fundamentals of creating databases and tables
-- Perfect starting point for DDL mastery!

-- ===============================================
-- 1. DATABASE OPERATIONS
-- ===============================================

-- 📋 BUSINESS SCENARIO: Setting up a new e-commerce system
-- We need to create databases for different environments

-- Create development database
DROP DATABASE IF EXISTS ecommerce_dev;
CREATE DATABASE ecommerce_dev
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci
COMMENT 'E-commerce development database';

-- Create production database  
DROP DATABASE IF EXISTS ecommerce_prod;
CREATE DATABASE ecommerce_prod
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci
COMMENT 'E-commerce production database';

-- Switch to development database
USE ecommerce_dev;

-- Show all databases
SHOW DATABASES;

-- Show current database
SELECT DATABASE();

-- ===============================================
-- 2. BASIC TABLE CREATION
-- ===============================================

-- 📋 BUSINESS SCENARIO: Customer management system
-- Create a customers table with essential information

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    date_of_birth DATE,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    customer_notes TEXT
) COMMENT 'Customer information table';

-- ✅ KEY POINTS:
-- - AUTO_INCREMENT creates unique IDs automatically
-- - NOT NULL ensures required fields are filled
-- - UNIQUE prevents duplicate emails
-- - DEFAULT sets automatic values
-- - COMMENT documents table purpose

-- 📋 BUSINESS SCENARIO: Product catalog management
-- Create products table with proper data types

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) COMMENT 'Product categories';

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(200) NOT NULL,
    product_code VARCHAR(50) UNIQUE NOT NULL,
    category_id INT,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    cost DECIMAL(10,2),
    stock_quantity INT DEFAULT 0,
    minimum_stock INT DEFAULT 10,
    weight DECIMAL(8,3),
    dimensions VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) COMMENT 'Product catalog';

-- ✅ KEY POINTS:
-- - DECIMAL(10,2) for precise money calculations
-- - Separate cost and price for profit tracking
-- - Stock management with minimum levels
-- - Automatic timestamp tracking
-- - ON UPDATE CURRENT_TIMESTAMP for modification tracking

-- ===============================================
-- 3. DATA TYPES DEMONSTRATION
-- ===============================================

-- 📋 BUSINESS SCENARIO: Employee records with various data types
CREATE TABLE employees_demo (
    -- Numeric types
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    salary DECIMAL(10,2),              -- Exact decimal for money
    bonus_percentage FLOAT(5,2),       -- Floating point for percentages
    years_experience TINYINT,          -- Small integer (0-255)
    employee_number BIGINT,            -- Large numbers
    
    -- String types
    first_name VARCHAR(50),            -- Variable length string
    department_code CHAR(5),           -- Fixed length string
    bio TEXT,                          -- Long text
    resume LONGTEXT,                   -- Very long text
    
    -- Date and time types
    hire_date DATE,                    -- Date only
    last_login DATETIME,               -- Date and time
    created_at TIMESTAMP,              -- Timestamp with timezone
    break_time TIME,                   -- Time only
    
    -- Boolean and special types
    is_manager BOOLEAN,                -- True/false
    profile_picture BLOB,              -- Binary data
    skills JSON,                       -- JSON data (MySQL 5.7+)
    
    -- Enum for predefined values
    employment_status ENUM('Active', 'Inactive', 'Terminated', 'On Leave'),
    
    COMMENT 'Demonstration of MySQL data types'
);

-- ✅ DATA TYPE BEST PRACTICES:
-- - Use DECIMAL for money, not FLOAT
-- - VARCHAR for variable strings, CHAR for fixed
-- - Choose smallest integer type that fits your data
-- - Use ENUM for predefined options
-- - JSON for flexible structured data

-- ===============================================
-- 4. TABLE INFORMATION AND MANAGEMENT
-- ===============================================

-- Show all tables in current database
SHOW TABLES;

-- Describe table structure
DESCRIBE customers;
DESC products;  -- Shorthand for DESCRIBE

-- Show detailed table information
SHOW CREATE TABLE customers;

-- Show table status and information
SHOW TABLE STATUS;
SHOW TABLE STATUS LIKE 'customers';

-- ===============================================
-- 5. TABLE MODIFICATION BASICS
-- ===============================================

-- 📋 BUSINESS SCENARIO: Adding customer loyalty program
-- Add new columns to existing table

ALTER TABLE customers 
ADD COLUMN loyalty_points INT DEFAULT 0 AFTER email;

ALTER TABLE customers 
ADD COLUMN membership_level ENUM('Bronze', 'Silver', 'Gold', 'Platinum') DEFAULT 'Bronze';

-- Modify existing column
ALTER TABLE customers 
MODIFY COLUMN phone VARCHAR(25);

-- Rename column
ALTER TABLE customers 
CHANGE COLUMN customer_notes notes TEXT;

-- Add multiple columns at once
ALTER TABLE products 
ADD COLUMN (
    brand VARCHAR(100),
    model VARCHAR(100),
    warranty_months INT DEFAULT 12
);

-- ===============================================
-- 6. DROPPING AND CLEANUP
-- ===============================================

-- Drop specific columns
ALTER TABLE employees_demo 
DROP COLUMN profile_picture,
DROP COLUMN resume;

-- Drop table completely
DROP TABLE IF EXISTS employees_demo;

-- ⚠️ WARNING: DROP operations are permanent!
-- Always backup before dropping in production

-- ===============================================
-- 7. PRACTICAL EXERCISES
-- ===============================================

-- 🏃‍♂️ EXERCISE 1: Create an orders table
-- Requirements:
-- - order_id (auto-increment primary key)
-- - customer_id (will link to customers later)
-- - order_date (timestamp with default current time)
-- - status (enum: Pending, Processing, Shipped, Delivered, Cancelled)
-- - total_amount (decimal for money)
-- - shipping_address (text)
-- - notes (text, nullable)

-- ✍️ YOUR SOLUTION HERE:


-- 🏃‍♂️ EXERCISE 2: Create an order_items table
-- Requirements:
-- - item_id (auto-increment primary key)
-- - order_id (will link to orders)
-- - product_id (will link to products)
-- - quantity (integer, not null)
-- - unit_price (decimal)
-- - total_price (decimal)

-- ✍️ YOUR SOLUTION HERE:


-- 🏃‍♂️ EXERCISE 3: Add audit columns to products table
-- Add these columns:
-- - created_by (varchar 50)
-- - updated_by (varchar 50)
-- - version (integer, default 1)

-- ✍️ YOUR SOLUTION HERE:


-- ===============================================
-- 💡 KEY TAKEAWAYS
-- ===============================================

/*
🎯 DDL FUNDAMENTALS:
✅ Database creation with proper charset and collation
✅ Table creation with appropriate data types
✅ Primary keys and auto-increment
✅ NOT NULL and DEFAULT constraints
✅ UNIQUE constraints for data integrity
✅ Comments for documentation

🚀 BEST PRACTICES:
✅ Choose appropriate data types for efficiency
✅ Use NOT NULL for required fields
✅ Add DEFAULT values where sensible
✅ Include comments for documentation
✅ Use consistent naming conventions
✅ Plan for future modifications

⚠️ SAFETY TIPS:
✅ Always use IF EXISTS when dropping
✅ Test DDL changes in development first
✅ Backup before major structure changes
✅ Use transactions for complex modifications

🔄 NEXT STEPS:
1. Practice with the exercises above
2. Move to 02-table-creation.sql for more complex examples
3. Learn about constraints in 03-constraints-intro.sql
*/