# Database Setup Guide

## 📋 Overview

This directory contains all the scripts needed to set up your practice database for learning MySQL joins. The database represents a realistic company structure with employees, departments, projects, and skills.

## 🗂️ Database Schema

### Tables Created:
1. **departments** - Company departments (HR, Engineering, etc.)
2. **employees** - Employee information with department relationships
3. **projects** - Company projects assigned to departments
4. **project_assignments** - Many-to-many relationship between employees and projects
5. **skills** - Available skills in the company
6. **employee_skills** - Many-to-many relationship between employees and their skills
7. **salary_history** - Historical salary changes for employees

### 🔗 Relationships:
- **One-to-Many**: Department → Employees
- **One-to-Many**: Department → Projects
- **Many-to-Many**: Employees ↔ Projects (via project_assignments)
- **Many-to-Many**: Employees ↔ Skills (via employee_skills)
- **Self-Reference**: Employee → Manager (within employees table)

## 🚀 Setup Instructions

### Method 1: MySQL Command Line
```bash
mysql -u your_username -p < 01-create-database.sql
```

### Method 2: MySQL Workbench
1. Open MySQL Workbench
2. Connect to your MySQL server
3. Open the `01-create-database.sql` file
4. Execute the entire script (Ctrl + Shift + Enter)

### Method 3: phpMyAdmin
1. Login to phpMyAdmin
2. Click "Import" tab
3. Choose the `01-create-database.sql` file
4. Click "Go"

## ✅ Verification

After running the setup script, you should see:
- Database `joins_practice` created
- 7 tables with sample data
- Verification output showing record counts

### Quick Test Query:
```sql
USE joins_practice;
SELECT 
    d.dept_name,
    COUNT(e.emp_id) as employee_count
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id
GROUP BY d.dept_id, d.dept_name
ORDER BY employee_count DESC;
```

## 📊 Sample Data Overview

- **7 Departments** (including one without employees)
- **15 Employees** (including one without department)
- **7 Projects** in various stages
- **Multiple Project Assignments** 
- **15 Different Skills**
- **Employee-Skill Relationships**
- **Salary History Records**

This diverse dataset provides excellent examples for all types of joins! 🎯

## 🔄 Reset Database

To reset the database and start fresh, simply run the script again. It includes `DROP DATABASE IF EXISTS` to clean up first.

---
**Next Step**: Head to `02-joins-guide/` to start learning about joins! 📚