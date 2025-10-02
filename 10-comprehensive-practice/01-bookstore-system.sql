-- ===============================================
-- COMPREHENSIVE PROJECT: Complete Bookstore System 📚
-- ===============================================
-- This project combines DDL, DML, and JOINS to create a complete bookstore database
-- Perfect for beginners to practice all MySQL concepts together!
-- ===============================================
-- 📋 BUSINESS REQUIREMENTS
-- ===============================================
/*
 Our bookstore needs a database system to manage:
 1. Books (title, author, price, stock, category)
 2. Authors (name, biography, country)
 3. Categories (fiction, non-fiction, science, etc.)
 4. Customers (personal info, membership level)
 5. Orders (customer purchases with multiple books)
 6. Reviews (customer book reviews and ratings)
 
 BUSINESS RULES:
 - Each book has one primary author but can have co-authors
 - Books belong to one category
 - Customers can place multiple orders
 - Each order can contain multiple books
 - Customers can review books they've purchased
 - Track inventory levels for stock management
 */
-- ===============================================
-- 1. DATABASE SETUP (DDL)
-- ===============================================
-- Create and use the bookstore database
DROP DATABASE IF EXISTS bookstore_system;
CREATE DATABASE bookstore_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bookstore_system;
-- ===============================================
-- 2. TABLE CREATION (DDL)
-- ===============================================
-- Authors table
CREATE TABLE authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    death_date DATE,
    nationality VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Categories table
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);
-- Books table
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    author_id INT NOT NULL,
    category_id INT NOT NULL,
    publication_date DATE,
    publisher VARCHAR(100),
    pages INT,
    price DECIMAL(8, 2) NOT NULL,
    stock_quantity INT DEFAULT 0,
    minimum_stock INT DEFAULT 5,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (author_id) REFERENCES authors(author_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    INDEX idx_title (title),
    INDEX idx_isbn (isbn),
    INDEX idx_author (author_id),
    INDEX idx_category (category_id)
);
-- Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    date_of_birth DATE,
    address TEXT,
    city VARCHAR(50),
    postal_code VARCHAR(20),
    country VARCHAR(50),
    membership_level ENUM('Bronze', 'Silver', 'Gold', 'Platinum') DEFAULT 'Bronze',
    total_spent DECIMAL(10, 2) DEFAULT 0.00,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);
-- Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM(
        'Pending',
        'Processing',
        'Shipped',
        'Delivered',
        'Cancelled'
    ) DEFAULT 'Pending',
    subtotal DECIMAL(10, 2) NOT NULL,
    tax_amount DECIMAL(8, 2) DEFAULT 0.00,
    shipping_cost DECIMAL(8, 2) DEFAULT 0.00,
    total_amount DECIMAL(10, 2) NOT NULL,
    shipping_address TEXT,
    notes TEXT,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    INDEX idx_customer (customer_id),
    INDEX idx_order_date (order_date),
    INDEX idx_status (status)
);
-- Order items table (many-to-many between orders and books)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    book_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(8, 2) NOT NULL,
    total_price DECIMAL(8, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    INDEX idx_order (order_id),
    INDEX idx_book (book_id)
);
-- Reviews table
CREATE TABLE reviews (
    review_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    customer_id INT NOT NULL,
    rating INT NOT NULL CHECK (
        rating >= 1
        AND rating <= 5
    ),
    review_text TEXT,
    review_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_verified_purchase BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    UNIQUE KEY unique_customer_book (customer_id, book_id),
    INDEX idx_book_rating (book_id, rating),
    INDEX idx_customer (customer_id)
);
-- ===============================================
-- 3. SAMPLE DATA INSERTION (DML)
-- ===============================================
-- Insert authors
INSERT INTO authors (
        first_name,
        last_name,
        birth_date,
        nationality,
        biography
    )
VALUES (
        'J.K.',
        'Rowling',
        '1965-07-31',
        'British',
        'British author best known for the Harry Potter series'
    ),
    (
        'George R.R.',
        'Martin',
        '1948-09-20',
        'American',
        'American novelist and short story writer in fantasy, horror, and science fiction'
    ),
    (
        'Agatha',
        'Christie',
        '1890-09-15',
        'British',
        'English writer known for her detective novels'
    ),
    (
        'Stephen',
        'King',
        '1947-09-21',
        'American',
        'American author of horror, supernatural fiction, suspense, and fantasy novels'
    ),
    (
        'Jane',
        'Austen',
        '1775-12-16',
        'British',
        'English novelist known for her wit and social commentary'
    ),
    (
        'Isaac',
        'Asimov',
        '1920-01-02',
        'American',
        'American writer and professor of biochemistry, known for science fiction'
    ),
    (
        'Mark',
        'Twain',
        '1835-11-30',
        'American',
        'American writer and humorist, author of Tom Sawyer and Huckleberry Finn'
    ),
    (
        'Virginia',
        'Woolf',
        '1882-01-25',
        'British',
        'English writer, considered one of the most important modernist authors'
    );
-- Insert categories
INSERT INTO categories (category_name, description)
VALUES (
        'Fantasy',
        'Books featuring magical or supernatural elements'
    ),
    (
        'Mystery',
        'Books involving puzzles, crimes, or unexplained events'
    ),
    (
        'Horror',
        'Books intended to frighten, unsettle, or create suspense'
    ),
    (
        'Romance',
        'Books focusing on relationships and romantic love'
    ),
    (
        'Science Fiction',
        'Books featuring futuristic concepts and advanced science'
    ),
    (
        'Classic Literature',
        'Timeless works of recognized literary merit'
    ),
    ('Biography', 'Books about real peoples lives'),
    (
        'History',
        'Books about past events and civilizations'
    );
-- Insert books
INSERT INTO books (
        title,
        isbn,
        author_id,
        category_id,
        publication_date,
        publisher,
        pages,
        price,
        stock_quantity
    )
VALUES (
        'Harry Potter and the Sorcerer''s Stone',
        '978-0439708180',
        1,
        1,
        '1997-06-26',
        'Scholastic',
        309,
        12.99,
        25
    ),
    (
        'Harry Potter and the Chamber of Secrets',
        '978-0439064873',
        1,
        1,
        '1998-07-02',
        'Scholastic',
        341,
        12.99,
        20
    ),
    (
        'A Game of Thrones',
        '978-0553103540',
        2,
        1,
        '1996-08-01',
        'Bantam',
        694,
        15.99,
        15
    ),
    (
        'Murder on the Orient Express',
        '978-0062693662',
        3,
        2,
        '1934-01-01',
        'William Morrow',
        256,
        14.99,
        30
    ),
    (
        'The Shining',
        '978-0307743657',
        4,
        3,
        '1977-01-28',
        'Doubleday',
        447,
        16.99,
        12
    ),
    (
        'Pride and Prejudice',
        '978-0141439518',
        5,
        6,
        '1813-01-28',
        'Penguin Classics',
        432,
        11.99,
        40
    ),
    (
        'Foundation',
        '978-0553293357',
        6,
        5,
        '1951-05-01',
        'Gnome Press',
        244,
        13.99,
        18
    ),
    (
        'Adventures of Huckleberry Finn',
        '978-0486280615',
        7,
        6,
        '1884-12-10',
        'Dover Publications',
        224,
        9.99,
        35
    ),
    (
        'Mrs. Dalloway',
        '978-0156628709',
        8,
        6,
        '1925-05-14',
        'Harcourt Brace',
        194,
        13.99,
        22
    );
-- Insert customers
INSERT INTO customers (
        first_name,
        last_name,
        email,
        phone,
        date_of_birth,
        address,
        city,
        postal_code,
        country,
        membership_level
    )
VALUES (
        'John',
        'Smith',
        'john.smith@email.com',
        '+1-555-0101',
        '1985-03-15',
        '123 Main St',
        'New York',
        '10001',
        'USA',
        'Silver'
    ),
    (
        'Sarah',
        'Johnson',
        'sarah.johnson@email.com',
        '+1-555-0102',
        '1990-07-22',
        '456 Oak Ave',
        'Los Angeles',
        '90210',
        'USA',
        'Gold'
    ),
    (
        'Mike',
        'Brown',
        'mike.brown@email.com',
        '+1-555-0103',
        '1988-11-08',
        '789 Pine Rd',
        'Chicago',
        '60601',
        'USA',
        'Bronze'
    ),
    (
        'Emily',
        'Davis',
        'emily.davis@email.com',
        '+1-555-0104',
        '1992-05-30',
        '321 Elm St',
        'Houston',
        '77001',
        'USA',
        'Bronze'
    ),
    (
        'David',
        'Wilson',
        'david.wilson@email.com',
        '+1-555-0105',
        '1987-09-12',
        '654 Maple Dr',
        'Phoenix',
        '85001',
        'USA',
        'Platinum'
    ),
    (
        'Lisa',
        'Garcia',
        'lisa.garcia@email.com',
        '+1-555-0106',
        '1991-01-25',
        '987 Cedar Ln',
        'Philadelphia',
        '19101',
        'USA',
        'Silver'
    );
-- Insert orders
INSERT INTO orders (
        customer_id,
        order_date,
        status,
        subtotal,
        tax_amount,
        shipping_cost,
        total_amount,
        shipping_address
    )
VALUES (
        1,
        '2024-01-15 10:30:00',
        'Delivered',
        25.98,
        2.34,
        5.99,
        34.31,
        '123 Main St, New York, NY 10001'
    ),
    (
        2,
        '2024-01-18 14:22:00',
        'Delivered',
        42.97,
        3.87,
        0.00,
        46.84,
        '456 Oak Ave, Los Angeles, CA 90210'
    ),
    (
        3,
        '2024-01-20 09:15:00',
        'Shipped',
        16.99,
        1.53,
        5.99,
        24.51,
        '789 Pine Rd, Chicago, IL 60601'
    ),
    (
        4,
        '2024-01-25 16:45:00',
        'Processing',
        39.97,
        3.60,
        5.99,
        49.56,
        '321 Elm St, Houston, TX 77001'
    ),
    (
        5,
        '2024-01-28 11:20:00',
        'Pending',
        27.98,
        2.52,
        0.00,
        30.50,
        '654 Maple Dr, Phoenix, AZ 85001'
    );
-- Insert order items
INSERT INTO order_items (
        order_id,
        book_id,
        quantity,
        unit_price,
        total_price
    )
VALUES -- Order 1: John Smith
    (1, 1, 1, 12.99, 12.99),
    -- Harry Potter 1
    (1, 2, 1, 12.99, 12.99),
    -- Harry Potter 2
    -- Order 2: Sarah Johnson  
    (2, 3, 1, 15.99, 15.99),
    -- Game of Thrones
    (2, 4, 1, 14.99, 14.99),
    -- Murder on Orient Express
    (2, 6, 1, 11.99, 11.99),
    -- Pride and Prejudice
    -- Order 3: Mike Brown
    (3, 5, 1, 16.99, 16.99),
    -- The Shining
    -- Order 4: Emily Davis
    (4, 7, 1, 13.99, 13.99),
    -- Foundation
    (4, 8, 1, 9.99, 9.99),
    -- Huckleberry Finn
    (4, 9, 1, 13.99, 13.99),
    -- Mrs. Dalloway
    -- Order 5: David Wilson
    (5, 1, 2, 12.99, 25.98);
-- Harry Potter 1 (2 copies)
-- Insert reviews
INSERT INTO reviews (
        book_id,
        customer_id,
        rating,
        review_text,
        is_verified_purchase
    )
VALUES (
        1,
        1,
        5,
        'Amazing book! My kids loved it and so did I. Great start to the series.',
        TRUE
    ),
    (
        2,
        1,
        5,
        'Even better than the first one. The mystery keeps you hooked!',
        TRUE
    ),
    (
        3,
        2,
        4,
        'Complex and engaging. Lots of characters to keep track of but worth it.',
        TRUE
    ),
    (
        4,
        2,
        5,
        'Classic Agatha Christie. The ending was completely unexpected!',
        TRUE
    ),
    (
        6,
        2,
        4,
        'Timeless romance. Austens wit shines through every page.',
        TRUE
    ),
    (
        5,
        3,
        3,
        'Too scary for me, but well written. King certainly knows horror.',
        TRUE
    ),
    (
        7,
        4,
        5,
        'Brilliant science fiction. Asimov was way ahead of his time.',
        TRUE
    ),
    (
        8,
        4,
        4,
        'Great American classic. Twains humor is still relevant today.',
        TRUE
    );
-- ===============================================
-- 4. COMMON BUSINESS QUERIES (JOINS + DML)
-- ===============================================
-- 📊 QUERY 1: Books with author and category information
SELECT b.title,
    CONCAT(a.first_name, ' ', a.last_name) as author_name,
    c.category_name,
    b.price,
    b.stock_quantity,
    b.publication_date
FROM books b
    INNER JOIN authors a ON b.author_id = a.author_id
    INNER JOIN categories c ON b.category_id = c.category_id
WHERE b.is_active = TRUE
ORDER BY b.title;
-- 📊 QUERY 2: Customer order history with total spent
SELECT CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    c.email,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    c.membership_level,
    MAX(o.order_date) as last_order_date
FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.membership_level
ORDER BY total_spent DESC;
-- 📊 QUERY 3: Best-selling books with review ratings
SELECT b.title,
    CONCAT(a.first_name, ' ', a.last_name) as author_name,
    SUM(oi.quantity) as total_sold,
    COUNT(r.review_id) as review_count,
    ROUND(AVG(r.rating), 2) as avg_rating,
    SUM(oi.total_price) as total_revenue
FROM books b
    INNER JOIN authors a ON b.author_id = a.author_id
    LEFT JOIN order_items oi ON b.book_id = oi.book_id
    LEFT JOIN reviews r ON b.book_id = r.book_id
GROUP BY b.book_id,
    b.title,
    a.first_name,
    a.last_name
HAVING total_sold > 0
ORDER BY total_sold DESC;
-- 📊 QUERY 4: Low stock alert (books below minimum stock)
SELECT b.title,
    CONCAT(a.first_name, ' ', a.last_name) as author_name,
    c.category_name,
    b.stock_quantity,
    b.minimum_stock,
    (b.minimum_stock - b.stock_quantity) as need_to_order
FROM books b
    INNER JOIN authors a ON b.author_id = a.author_id
    INNER JOIN categories c ON b.category_id = c.category_id
WHERE b.stock_quantity <= b.minimum_stock
    AND b.is_active = TRUE
ORDER BY need_to_order DESC;
-- 📊 QUERY 5: Monthly sales report
SELECT DATE_FORMAT(o.order_date, '%Y-%m') as month,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_revenue,
    AVG(o.total_amount) as avg_order_value,
    COUNT(DISTINCT o.customer_id) as unique_customers
FROM orders o
WHERE o.status IN ('Delivered', 'Shipped')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY month DESC;
-- ===============================================
-- 5. ADVANCED CHALLENGES 🚀
-- ===============================================
-- 🏆 CHALLENGE 1: Find customers who bought books from multiple categories
SELECT CONCAT(c.first_name, ' ', c.last_name) as customer_name,
    COUNT(DISTINCT cat.category_id) as categories_purchased,
    GROUP_CONCAT(
        DISTINCT cat.category_name
        ORDER BY cat.category_name
    ) as categories
FROM customers c
    INNER JOIN orders o ON c.customer_id = o.customer_id
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN books b ON oi.book_id = b.book_id
    INNER JOIN categories cat ON b.category_id = cat.category_id
GROUP BY c.customer_id,
    c.first_name,
    c.last_name
HAVING categories_purchased > 1
ORDER BY categories_purchased DESC;
-- 🏆 CHALLENGE 2: Authors with highest average book ratings
SELECT CONCAT(a.first_name, ' ', a.last_name) as author_name,
    COUNT(DISTINCT b.book_id) as books_published,
    COUNT(r.review_id) as total_reviews,
    ROUND(AVG(r.rating), 2) as avg_rating,
    MAX(r.rating) as highest_rating,
    MIN(r.rating) as lowest_rating
FROM authors a
    INNER JOIN books b ON a.author_id = b.author_id
    LEFT JOIN reviews r ON b.book_id = r.book_id
GROUP BY a.author_id,
    a.first_name,
    a.last_name
HAVING total_reviews > 0
ORDER BY avg_rating DESC,
    total_reviews DESC;
-- 🏆 CHALLENGE 3: Update customer membership levels based on spending
UPDATE customers c
SET membership_level = CASE
        WHEN c.total_spent >= 200 THEN 'Platinum'
        WHEN c.total_spent >= 100 THEN 'Gold'
        WHEN c.total_spent >= 50 THEN 'Silver'
        ELSE 'Bronze'
    END
WHERE c.customer_id IN (
        SELECT customer_id
        FROM (
                SELECT customer_id,
                    SUM(total_amount) as total_spent
                FROM orders
                WHERE status = 'Delivered'
                GROUP BY customer_id
            ) customer_totals
    );
-- ===============================================
-- 6. PRACTICE EXERCISES 📝
-- ===============================================
-- 🏃‍♂️ EXERCISE 1: Create a view for book catalog with all details
-- Requirements: Include book title, author name, category, price, stock, and average rating
-- ✍️ YOUR SOLUTION HERE:
-- 🏃‍♂️ EXERCISE 2: Find the most popular author by total book sales
-- Requirements: Show author name, total books sold, and total revenue generated
-- ✍️ YOUR SOLUTION HERE:
-- 🏃‍♂️ EXERCISE 3: Create a stored procedure to process a new order
-- Requirements: Insert order and order items, update stock quantities
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- 💡 KEY LEARNING OUTCOMES
-- ===============================================
/*
 🎯 SKILLS DEMONSTRATED:
 ✅ Database design with proper relationships
 ✅ DDL: CREATE tables with constraints and indexes
 ✅ DML: INSERT, UPDATE with complex data
 ✅ JOINS: Multiple table queries for business insights
 ✅ Aggregation: GROUP BY with statistical functions
 ✅ Subqueries: Complex filtering and calculations
 ✅ Data integrity: Foreign keys and constraints
 
 🚀 REAL-WORLD APPLICATIONS:
 ✅ E-commerce order management
 ✅ Inventory tracking and alerts
 ✅ Customer relationship management
 ✅ Sales reporting and analytics
 ✅ Review and rating systems
 ✅ Business intelligence queries
 
 ⭐ ADVANCED CONCEPTS USED:
 ✅ Many-to-many relationships (order_items)
 ✅ Self-referencing queries
 ✅ Conditional updates
 ✅ Date/time functions
 ✅ String manipulation (CONCAT, GROUP_CONCAT)
 ✅ Statistical analysis (AVG, COUNT, SUM)
 
 🔄 NEXT STEPS:
 1. Complete the practice exercises
 2. Add more complex features (discounts, shipping)
 3. Create views and stored procedures
 4. Implement full-text search
 5. Add audit trails and logging
 */