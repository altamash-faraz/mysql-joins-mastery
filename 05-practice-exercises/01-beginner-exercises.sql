-- ===============================================
-- BEGINNER MySQL JOINS Exercises 🟢
-- ===============================================
-- Perfect for those new to joins! Start here.
-- Try to solve each exercise before looking at solutions.
USE joins_practice;
-- ===============================================
-- EXERCISE 1: Basic INNER JOIN 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION: 
-- Show all employees with their department names and locations.
-- Only include employees who are assigned to a department.
-- 💡 HINTS:
-- - Use INNER JOIN between employees and departments
-- - Join on dept_id columns
-- - Select employee name, department name, and location
-- 🎯 EXPECTED RESULT: 14 rows (excludes employees without departments)
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 2: LEFT JOIN Basics 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Show ALL employees, including those without departments.
-- Display 'No Department' for employees not assigned to any department.
-- 💡 HINTS:
-- - Use LEFT JOIN to include all employees
-- - Use COALESCE or CASE to handle NULL department names
-- - Should include employee without department assignment
-- 🎯 EXPECTED RESULT: 15 rows (includes all employees)
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 3: Counting with LEFT JOIN 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- How many employees work in each department? 
-- Include departments that have zero employees.
-- 💡 HINTS:
-- - Use COUNT() with LEFT JOIN
-- - Join departments to employees (not employees to departments!)
-- - GROUP BY department information
-- - COUNT(employee_id) will count non-NULL employee IDs
-- 🎯 EXPECTED RESULT: 7 rows (one for each department, including Research with 0 employees)
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 4: Finding Unmatched Records 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Which employees are not assigned to any projects?
-- 💡 HINTS:
-- - Use LEFT JOIN between employees and project_assignments
-- - Use WHERE IS NULL to find unmatched records
-- - Include employee names and job titles
-- 🎯 EXPECTED RESULT: Several employees who are not on any project
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 5: Simple Self JOIN 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Show employees along with their manager's name.
-- Only show employees who have a manager assigned.
-- 💡 HINTS:
-- - Join employees table with itself
-- - Use different aliases (e.g., emp and mgr)
-- - Join on manager_id = emp_id
-- - Use INNER JOIN to only show employees with managers
-- 🎯 EXPECTED RESULT: About 11-12 rows (employees who have managers)
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 6: Three-Table JOIN 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Show project assignments with project name, employee name, and department name.
-- 💡 HINTS:
-- - You need: project_assignments, employees, projects, departments
-- - Start with project_assignments as the base
-- - Join to get employee info, then project info, then department info
-- - Use INNER JOINs since you only want complete assignment information
-- 🎯 EXPECTED RESULT: Multiple rows showing complete assignment details
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 7: Department without Projects 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Which departments don't have any projects assigned?
-- 💡 HINTS:
-- - Use LEFT JOIN between departments and projects
-- - Use WHERE IS NULL to find departments without projects
-- - Show department name and location
-- 🎯 EXPECTED RESULT: Departments that don't have projects
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 8: Employee Skills Query 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Show all employees who have 'JavaScript' skill.
-- Include their skill proficiency level.
-- 💡 HINTS:
-- - Join employees → employee_skills → skills
-- - Filter for skill_name = 'JavaScript'
-- - Show employee name and proficiency level
-- 🎯 EXPECTED RESULT: Employees with JavaScript skill and their proficiency
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 9: Conditional Data Display 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Show all employees with their salary and a category:
-- 'High Earner' if salary > 100000, otherwise 'Regular Earner'
-- 💡 HINTS:
-- - Join employees with departments for context
-- - Use CASE statement for salary categorization
-- - Show employee name, department, salary, and category
-- 🎯 EXPECTED RESULT: All employees with salary categories
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- EXERCISE 10: Project Team Size 🟢
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- For each project, show the project name and how many team members are assigned.
-- Include projects with zero team members.
-- 💡 HINTS:
-- - Use LEFT JOIN from projects to project_assignments
-- - COUNT the assignments for each project
-- - GROUP BY project information
-- - Projects with no assignments should show 0
-- 🎯 EXPECTED RESULT: All projects with their team member count
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- 🎯 CHALLENGE BONUS: Complex Beginner Query 🟢+
-- ===============================================
-- 📋 BUSINESS QUESTION:
-- Create a department summary showing:
-- - Department name and location
-- - Number of employees
-- - Number of projects 
-- - Average employee salary (rounded to 2 decimals)
-- Include departments with zero employees or projects.
-- 💡 HINTS:
-- - This requires joining departments with both employees and projects
-- - You might need multiple LEFT JOINs
-- - Use COUNT() and AVG() functions
-- - GROUP BY department information
-- - Use ROUND() for the average salary
-- 🎯 EXPECTED RESULT: Complete department summary with all metrics
-- ✍️ YOUR SOLUTION HERE:
-- ===============================================
-- 📚 BEGINNER EXERCISES COMPLETE! 
-- ===============================================
/*
 🎉 CONGRATULATIONS! 
 
 If you completed these exercises, you now understand:
 ✅ Basic INNER JOIN syntax and usage
 ✅ LEFT JOIN for including all records from one table
 ✅ Finding unmatched records with LEFT JOIN + WHERE IS NULL
 ✅ Self JOINs for hierarchical data
 ✅ Three-table JOINs
 ✅ Basic aggregation with JOINs
 ✅ Conditional logic in SELECT statements
 
 🚀 NEXT STEPS:
 1. Check your answers against 01-beginner-solutions.sql
 2. Understand any differences in approach
 3. Move on to 02-intermediate-exercises.sql
 4. Practice these concepts with your own data!
 
 💡 REMEMBER:
 - Joins are all about relationships between tables
 - Think about the business question first, then the technical solution
 - Practice makes perfect - the more you practice, the more intuitive joins become!
 
 Happy querying! 🎯
 */