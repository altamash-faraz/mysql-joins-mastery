-- ===============================================
-- MySQL Joins Practice Database Setup
-- ===============================================
-- This script creates a realistic company database
-- with multiple related tables for join practice
-- Create the database
DROP DATABASE IF EXISTS joins_practice;
CREATE DATABASE joins_practice;
USE joins_practice;
-- ===============================================
-- 1. DEPARTMENTS TABLE
-- ===============================================
CREATE TABLE departments (
    dept_id INT PRIMARY KEY AUTO_INCREMENT,
    dept_name VARCHAR(50) NOT NULL,
    location VARCHAR(50),
    budget DECIMAL(12, 2),
    manager_id INT
);
INSERT INTO departments (dept_name, location, budget, manager_id)
VALUES ('Human Resources', 'New York', 150000.00, 1),
    ('Engineering', 'San Francisco', 800000.00, 2),
    ('Marketing', 'Los Angeles', 300000.00, 3),
    ('Finance', 'New York', 250000.00, 4),
    ('Sales', 'Chicago', 400000.00, 5),
    ('Research', 'Boston', 600000.00, NULL),
    -- No manager assigned yet
    ('Customer Support', 'Austin', 200000.00, 6);
-- ===============================================
-- 2. EMPLOYEES TABLE
-- ===============================================
CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    hire_date DATE,
    job_title VARCHAR(100),
    salary DECIMAL(10, 2),
    dept_id INT,
    manager_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);
INSERT INTO employees (
        first_name,
        last_name,
        email,
        phone,
        hire_date,
        job_title,
        salary,
        dept_id,
        manager_id
    )
VALUES -- HR Department (dept_id = 1)
    (
        'Sarah',
        'Johnson',
        'sarah.johnson@company.com',
        '555-0101',
        '2020-01-15',
        'HR Director',
        95000.00,
        1,
        NULL
    ),
    (
        'Mike',
        'Chen',
        'mike.chen@company.com',
        '555-0102',
        '2021-03-22',
        'HR Specialist',
        55000.00,
        1,
        1
    ),
    -- Engineering Department (dept_id = 2)
    (
        'David',
        'Rodriguez',
        'david.rodriguez@company.com',
        '555-0201',
        '2019-08-10',
        'Engineering Director',
        135000.00,
        2,
        NULL
    ),
    (
        'Emma',
        'Wilson',
        'emma.wilson@company.com',
        '555-0202',
        '2020-11-05',
        'Senior Developer',
        105000.00,
        2,
        3
    ),
    (
        'James',
        'Taylor',
        'james.taylor@company.com',
        '555-0203',
        '2021-06-15',
        'Frontend Developer',
        85000.00,
        2,
        3
    ),
    (
        'Lisa',
        'Anderson',
        'lisa.anderson@company.com',
        '555-0204',
        '2022-01-20',
        'Backend Developer',
        90000.00,
        2,
        3
    ),
    -- Marketing Department (dept_id = 3)
    (
        'Jennifer',
        'Brown',
        'jennifer.brown@company.com',
        '555-0301',
        '2020-05-12',
        'Marketing Director',
        110000.00,
        3,
        NULL
    ),
    (
        'Robert',
        'Davis',
        'robert.davis@company.com',
        '555-0302',
        '2021-09-08',
        'Marketing Specialist',
        62000.00,
        3,
        7
    ),
    -- Finance Department (dept_id = 4)
    (
        'Amanda',
        'Miller',
        'amanda.miller@company.com',
        '555-0401',
        '2019-12-03',
        'Finance Director',
        125000.00,
        4,
        NULL
    ),
    (
        'Kevin',
        'Garcia',
        'kevin.garcia@company.com',
        '555-0402',
        '2022-02-14',
        'Financial Analyst',
        70000.00,
        4,
        9
    ),
    -- Sales Department (dept_id = 5)
    (
        'Michelle',
        'Martinez',
        'michelle.martinez@company.com',
        '555-0501',
        '2020-07-20',
        'Sales Director',
        115000.00,
        5,
        NULL
    ),
    (
        'Chris',
        'Lopez',
        'chris.lopez@company.com',
        '555-0502',
        '2021-04-30',
        'Sales Representative',
        65000.00,
        5,
        11
    ),
    -- Customer Support (dept_id = 7)
    (
        'Rachel',
        'White',
        'rachel.white@company.com',
        '555-0701',
        '2021-10-12',
        'Support Manager',
        75000.00,
        7,
        NULL
    ),
    (
        'Alex',
        'Thompson',
        'alex.thompson@company.com',
        '555-0702',
        '2022-05-25',
        'Support Specialist',
        50000.00,
        7,
        13
    ),
    -- Employee without department (for demonstration)
    (
        'John',
        'Freelancer',
        'john.freelancer@company.com',
        '555-9999',
        '2023-01-01',
        'Consultant',
        80000.00,
        NULL,
        NULL
    );
-- ===============================================
-- 3. PROJECTS TABLE
-- ===============================================
CREATE TABLE projects (
    project_id INT PRIMARY KEY AUTO_INCREMENT,
    project_name VARCHAR(100) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    budget DECIMAL(12, 2),
    status ENUM(
        'Planning',
        'In Progress',
        'Completed',
        'On Hold'
    ),
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);
INSERT INTO projects (
        project_name,
        description,
        start_date,
        end_date,
        budget,
        status,
        dept_id
    )
VALUES (
        'Website Redesign',
        'Complete overhaul of company website',
        '2023-01-15',
        '2023-06-30',
        150000.00,
        'Completed',
        2
    ),
    (
        'Mobile App Development',
        'Native iOS and Android apps',
        '2023-03-01',
        '2023-12-31',
        300000.00,
        'In Progress',
        2
    ),
    (
        'Marketing Campaign Q4',
        'Holiday season marketing push',
        '2023-10-01',
        '2023-12-31',
        75000.00,
        'Planning',
        3
    ),
    (
        'HR System Upgrade',
        'Modernize HR management system',
        '2023-02-01',
        '2023-08-31',
        100000.00,
        'In Progress',
        1
    ),
    (
        'Sales Training Program',
        'Comprehensive sales team training',
        '2023-05-01',
        '2023-07-31',
        50000.00,
        'Completed',
        5
    ),
    (
        'Customer Portal',
        'Self-service customer portal',
        '2023-07-01',
        '2024-02-29',
        200000.00,
        'In Progress',
        7
    ),
    (
        'Research Initiative',
        'New product research project',
        '2023-09-01',
        '2024-06-30',
        400000.00,
        'Planning',
        6
    );
-- ===============================================
-- 4. PROJECT_ASSIGNMENTS TABLE
-- ===============================================
CREATE TABLE project_assignments (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,
    project_id INT,
    role VARCHAR(50),
    hours_allocated DECIMAL(5, 2),
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);
INSERT INTO project_assignments (
        emp_id,
        project_id,
        role,
        hours_allocated,
        start_date,
        end_date
    )
VALUES -- Website Redesign (project_id = 1)
    (
        3,
        1,
        'Project Lead',
        40.00,
        '2023-01-15',
        '2023-06-30'
    ),
    (
        4,
        1,
        'Senior Developer',
        35.00,
        '2023-01-15',
        '2023-06-30'
    ),
    (
        5,
        1,
        'Frontend Developer',
        40.00,
        '2023-01-15',
        '2023-06-30'
    ),
    (
        7,
        1,
        'Marketing Liaison',
        10.00,
        '2023-01-15',
        '2023-06-30'
    ),
    -- Mobile App Development (project_id = 2)
    (
        3,
        2,
        'Project Lead',
        30.00,
        '2023-03-01',
        '2023-12-31'
    ),
    (
        4,
        2,
        'iOS Developer',
        40.00,
        '2023-03-01',
        '2023-12-31'
    ),
    (
        6,
        2,
        'Android Developer',
        40.00,
        '2023-03-01',
        '2023-12-31'
    ),
    -- Marketing Campaign Q4 (project_id = 3)
    (
        7,
        3,
        'Campaign Manager',
        40.00,
        '2023-10-01',
        '2023-12-31'
    ),
    (
        8,
        3,
        'Marketing Specialist',
        35.00,
        '2023-10-01',
        '2023-12-31'
    ),
    -- HR System Upgrade (project_id = 4)
    (
        1,
        4,
        'Business Lead',
        20.00,
        '2023-02-01',
        '2023-08-31'
    ),
    (
        2,
        4,
        'HR Specialist',
        15.00,
        '2023-02-01',
        '2023-08-31'
    ),
    (
        6,
        4,
        'Developer',
        40.00,
        '2023-02-01',
        '2023-08-31'
    ),
    -- Sales Training Program (project_id = 5)
    (
        11,
        5,
        'Program Lead',
        30.00,
        '2023-05-01',
        '2023-07-31'
    ),
    (
        12,
        5,
        'Trainee',
        40.00,
        '2023-05-01',
        '2023-07-31'
    ),
    -- Customer Portal (project_id = 6)
    (
        13,
        6,
        'Project Manager',
        25.00,
        '2023-07-01',
        '2024-02-29'
    ),
    (
        14,
        6,
        'Support Specialist',
        15.00,
        '2023-07-01',
        '2024-02-29'
    ),
    (
        4,
        6,
        'Technical Lead',
        30.00,
        '2023-07-01',
        '2024-02-29'
    );
-- ===============================================
-- 5. SKILLS TABLE
-- ===============================================
CREATE TABLE skills (
    skill_id INT PRIMARY KEY AUTO_INCREMENT,
    skill_name VARCHAR(50) NOT NULL,
    category VARCHAR(30)
);
INSERT INTO skills (skill_name, category)
VALUES ('JavaScript', 'Programming'),
    ('Python', 'Programming'),
    ('Java', 'Programming'),
    ('React', 'Frontend'),
    ('Vue.js', 'Frontend'),
    ('Node.js', 'Backend'),
    ('MySQL', 'Database'),
    ('PostgreSQL', 'Database'),
    ('Project Management', 'Management'),
    ('Digital Marketing', 'Marketing'),
    ('Data Analysis', 'Analytics'),
    ('UI/UX Design', 'Design'),
    ('Communication', 'Soft Skills'),
    ('Leadership', 'Management'),
    ('Customer Service', 'Service');
-- ===============================================
-- 6. EMPLOYEE_SKILLS TABLE (Many-to-Many)
-- ===============================================
CREATE TABLE employee_skills (
    emp_id INT,
    skill_id INT,
    proficiency_level ENUM('Beginner', 'Intermediate', 'Advanced', 'Expert'),
    years_experience DECIMAL(3, 1),
    PRIMARY KEY (emp_id, skill_id),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id),
    FOREIGN KEY (skill_id) REFERENCES skills(skill_id)
);
INSERT INTO employee_skills (
        emp_id,
        skill_id,
        proficiency_level,
        years_experience
    )
VALUES -- David Rodriguez (Engineering Director)
    (3, 1, 'Expert', 8.0),
    (3, 6, 'Advanced', 6.0),
    (3, 9, 'Expert', 10.0),
    (3, 14, 'Advanced', 8.0),
    -- Emma Wilson (Senior Developer)
    (4, 1, 'Expert', 6.0),
    (4, 4, 'Expert', 5.0),
    (4, 7, 'Advanced', 4.0),
    -- James Taylor (Frontend Developer)
    (5, 1, 'Advanced', 3.0),
    (5, 4, 'Expert', 4.0),
    (5, 12, 'Intermediate', 2.0),
    -- Lisa Anderson (Backend Developer)
    (6, 2, 'Advanced', 4.0),
    (6, 6, 'Advanced', 3.0),
    (6, 7, 'Expert', 5.0),
    -- Jennifer Brown (Marketing Director)
    (7, 10, 'Expert', 7.0),
    (7, 11, 'Advanced', 5.0),
    (7, 9, 'Advanced', 6.0),
    -- Michelle Martinez (Sales Director)
    (11, 13, 'Expert', 8.0),
    (11, 14, 'Expert', 7.0),
    (11, 9, 'Advanced', 5.0),
    -- Rachel White (Support Manager)
    (13, 15, 'Expert', 6.0),
    (13, 13, 'Expert', 7.0),
    (13, 9, 'Intermediate', 3.0);
-- ===============================================
-- 7. SALARY_HISTORY TABLE
-- ===============================================
CREATE TABLE salary_history (
    history_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,
    old_salary DECIMAL(10, 2),
    new_salary DECIMAL(10, 2),
    change_date DATE,
    reason VARCHAR(100),
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);
INSERT INTO salary_history (
        emp_id,
        old_salary,
        new_salary,
        change_date,
        reason
    )
VALUES (
        3,
        120000.00,
        135000.00,
        '2023-01-01',
        'Annual raise'
    ),
    (
        4,
        95000.00,
        105000.00,
        '2023-01-01',
        'Promotion to Senior'
    ),
    (
        5,
        75000.00,
        85000.00,
        '2022-12-15',
        'Performance bonus'
    ),
    (
        7,
        100000.00,
        110000.00,
        '2023-01-01',
        'Annual raise'
    ),
    (
        11,
        105000.00,
        115000.00,
        '2023-01-01',
        'Annual raise'
    );
-- ===============================================
-- DATA VERIFICATION QUERIES
-- ===============================================
-- Quick verification of data
SELECT 'Departments' as Table_Name,
    COUNT(*) as Record_Count
FROM departments
UNION ALL
SELECT 'Employees',
    COUNT(*)
FROM employees
UNION ALL
SELECT 'Projects',
    COUNT(*)
FROM projects
UNION ALL
SELECT 'Project Assignments',
    COUNT(*)
FROM project_assignments
UNION ALL
SELECT 'Skills',
    COUNT(*)
FROM skills
UNION ALL
SELECT 'Employee Skills',
    COUNT(*)
FROM employee_skills
UNION ALL
SELECT 'Salary History',
    COUNT(*)
FROM salary_history;
-- Show database structure
SHOW TABLES;