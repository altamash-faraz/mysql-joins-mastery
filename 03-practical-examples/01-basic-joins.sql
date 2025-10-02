-- ===============================================
-- BASIC MySQL JOINS Examples
-- ===============================================
-- Perfect for beginners to understand join concepts
-- Each example includes business context and explanation
USE joins_practice;
-- ===============================================
-- 1. INNER JOIN Examples
-- ===============================================
-- 📋 BUSINESS QUESTION: Show all employees with their department information
-- 🎯 JOIN TYPE: INNER JOIN (only employees who have departments)
SELECT e.first_name,
    e.last_name,
    e.job_title,
    d.dept_name,
    d.location
FROM employees e
    INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name,
    e.last_name;
-- ✅ RESULT: 14 rows (excludes John Freelancer who has no department)
-- 💡 EXPLANATION: Only shows employees assigned to departments
-- 📋 BUSINESS QUESTION: Which employees are working on projects?
-- 🎯 JOIN TYPE: INNER JOIN (employees + projects through assignments)
SELECT DISTINCT e.first_name,
    e.last_name,
    e.job_title,
    'Has Project Assignment' as status
FROM employees e
    INNER JOIN project_assignments pa ON e.emp_id = pa.emp_id
ORDER BY e.last_name;
-- ✅ RESULT: Shows only employees with project assignments
-- 💡 EXPLANATION: DISTINCT eliminates duplicates for employees on multiple projects
-- ===============================================
-- 2. LEFT JOIN Examples  
-- ===============================================
-- 📋 BUSINESS QUESTION: Show ALL employees, even those without departments
-- 🎯 JOIN TYPE: LEFT JOIN (preserve all employees)
SELECT e.first_name,
    e.last_name,
    e.job_title,
    COALESCE(d.dept_name, 'No Department') as department,
    COALESCE(d.location, 'N/A') as location
FROM employees e
    LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_name IS NULL,
    e.last_name;
-- ✅ RESULT: 15 rows (includes John Freelancer with 'No Department')
-- 💡 EXPLANATION: COALESCE handles NULL values gracefully
-- 🔥 TIP: ORDER BY d.dept_name IS NULL puts employees without departments at the end
-- 📋 BUSINESS QUESTION: Show all employees and their project count (including 0)
-- 🎯 JOIN TYPE: LEFT JOIN + COUNT
SELECT e.first_name,
    e.last_name,
    COUNT(pa.project_id) as project_count,
    CASE
        WHEN COUNT(pa.project_id) = 0 THEN 'No Projects'
        WHEN COUNT(pa.project_id) = 1 THEN '1 Project'
        ELSE CONCAT(COUNT(pa.project_id), ' Projects')
    END as project_status
FROM employees e
    LEFT JOIN project_assignments pa ON e.emp_id = pa.emp_id
GROUP BY e.emp_id,
    e.first_name,
    e.last_name
ORDER BY project_count DESC,
    e.last_name;
-- ✅ RESULT: All employees with their project counts (0, 1, 2, etc.)
-- 💡 EXPLANATION: LEFT JOIN ensures employees with 0 projects are included
-- 🔥 TIP: CASE statement creates user-friendly status messages
-- ===============================================
-- 3. Simple Multiple Table JOINs
-- ===============================================
-- 📋 BUSINESS QUESTION: Show project assignments with full details
-- 🎯 JOIN TYPE: Multiple INNER JOINs
SELECT p.project_name,
    CONCAT(e.first_name, ' ', e.last_name) as employee_name,
    e.job_title,
    d.dept_name,
    pa.role as project_role,
    pa.hours_allocated
FROM project_assignments pa
    INNER JOIN employees e ON pa.emp_id = e.emp_id
    INNER JOIN projects p ON pa.project_id = p.project_id
    INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY p.project_name,
    pa.role;
-- ✅ RESULT: Complete project assignment details
-- 💡 EXPLANATION: Chains multiple INNER JOINs to combine related information
-- 🔥 TIP: Join order doesn't matter for INNER JOINs, but clarity does!
-- ===============================================
-- 4. Finding Unmatched Records
-- ===============================================
-- 📋 BUSINESS QUESTION: Which departments have no employees?
-- 🎯 JOIN TYPE: LEFT JOIN + WHERE IS NULL
SELECT d.dept_name,
    d.location,
    d.budget,
    'No Employees Assigned' as status
FROM departments d
    LEFT JOIN employees e ON d.dept_id = e.dept_id
WHERE e.emp_id IS NULL;
-- ✅ RESULT: Shows departments without employees (Research department)
-- 💡 EXPLANATION: LEFT JOIN + WHERE NULL finds unmatched records
-- 🔥 TIP: This pattern is super useful for data quality checks!
-- 📋 BUSINESS QUESTION: Which employees have no project assignments?
-- 🎯 JOIN TYPE: LEFT JOIN + WHERE IS NULL
SELECT e.first_name,
    e.last_name,
    e.job_title,
    d.dept_name,
    'Available for Projects' as status
FROM employees e
    LEFT JOIN project_assignments pa ON e.emp_id = pa.emp_id
    LEFT JOIN departments d ON e.dept_id = d.dept_id
WHERE pa.emp_id IS NULL
ORDER BY e.last_name;
-- ✅ RESULT: Employees not assigned to any projects
-- 💡 EXPLANATION: Great for resource planning and identifying available staff
-- ===============================================
-- 5. Basic Conditional JOINs
-- ===============================================
-- 📋 BUSINESS QUESTION: Show employees and their managers
-- 🎯 JOIN TYPE: Self JOIN (table joined with itself)
SELECT emp.first_name as employee_first,
    emp.last_name as employee_last,
    emp.job_title,
    CONCAT(mgr.first_name, ' ', mgr.last_name) as manager_name,
    mgr.job_title as manager_title
FROM employees emp
    LEFT JOIN employees mgr ON emp.manager_id = mgr.emp_id
WHERE emp.manager_id IS NOT NULL -- Only show employees who have managers
ORDER BY manager_name,
    emp.last_name;
-- ✅ RESULT: Employee-manager relationships
-- 💡 EXPLANATION: Self JOIN connects employees table to itself
-- 🔥 TIP: Use different aliases (emp, mgr) to distinguish the roles
-- ===============================================
-- 6. Simple Aggregation with JOINs
-- ===============================================
-- 📋 BUSINESS QUESTION: How many employees does each department have?
-- 🎯 JOIN TYPE: RIGHT JOIN + COUNT (to include departments with 0 employees)
SELECT d.dept_name,
    d.location,
    COUNT(e.emp_id) as employee_count,
    CASE
        WHEN COUNT(e.emp_id) = 0 THEN 'Understaffed'
        WHEN COUNT(e.emp_id) <= 2 THEN 'Small Team'
        WHEN COUNT(e.emp_id) <= 4 THEN 'Medium Team'
        ELSE 'Large Team'
    END as team_size
FROM employees e
    RIGHT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.dept_id,
    d.dept_name,
    d.location
ORDER BY employee_count DESC;
-- ✅ RESULT: Department sizes including empty departments
-- 💡 EXPLANATION: RIGHT JOIN ensures all departments appear, even with 0 employees
-- 🔥 TIP: CASE statement categorizes team sizes for better insights
-- ===============================================
-- 💡 KEY TAKEAWAYS FROM BASIC JOINS
-- ===============================================
/*
 🎯 INNER JOIN: "Show me only the matches"
 - Use when you need data that exists in both tables
 - Most common join type (~80% of use cases)
 - Example: Employees WITH departments
 
 🎯 LEFT JOIN: "Show me everything from the left, matches from right"
 - Use when you want all records from the first table
 - Perfect for "including zeros" scenarios
 - Example: ALL employees, even those without departments
 
 🎯 Self JOIN: "Table joined with itself"
 - Use for hierarchical data (employee-manager, category-subcategory)
 - Always use different aliases to avoid confusion
 - Example: Employees and their managers
 
 🎯 Finding Unmatched: LEFT JOIN + WHERE IS NULL
 - Perfect for data quality checks
 - Find orphaned records
 - Example: Departments without employees
 
 🔥 PERFORMANCE TIPS:
 1. Always have indexes on join columns
 2. Filter early with WHERE clauses
 3. Use LIMIT when testing large queries
 4. Check execution plans with EXPLAIN
 
 🚀 NEXT STEPS:
 1. Practice these queries with your own variations
 2. Try changing JOIN types and see different results
 3. Move to intermediate-joins.sql for more complex scenarios
 */