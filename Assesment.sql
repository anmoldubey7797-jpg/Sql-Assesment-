DROP TABLE IF EXISTS department
DROP TABLE IF EXISTS employees
-- Department Table
CREATE TABLE departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

INSERT INTO departments (dept_id, dept_name) VALUES
(1, 'IT'),
(2, 'HR'),
(3, 'Sales'),
(4, 'Finance'),
(5, 'Marketing');

-- Employees Table
CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    name VARCHAR(50),
    department_id INT,
    salary INT,
    manager_id INT NULL,
    hire_date DATE,
    FOREIGN KEY (department_id) REFERENCES departments(dept_id)
);

-- Sample Data
INSERT INTO employees (emp_id, name, department_id, salary, manager_id, hire_date) VALUES
(1, 'Raj', 1, 90000, NULL, '2020-01-15'),   -- CEO (no manager)
(2, 'Amit', 1, 75000, 1, '2021-02-10'),
(3, 'Sita', 2, 50000, 1, '2022-06-18'),
(4, 'Neha', 3, 45000, 2, '2023-01-05'),
(5, 'Karan', 4, 92000, 1, '2021-09-20'),
(6, 'Priya', 4, 70000, 5, '2022-11-25'),
(7, 'Vikram', 2, 55000, 3, '2023-07-11'),
(8, 'Rohit', 1, 93000, 2, '2024-01-19'),
(9, 'Anjali', 5, 48000, 1, '2022-03-23'),
(10, 'Deepak', 3, 52000, 2, '2024-05-30'),
(11, 'Meena', 4, 82000, 5, '2021-08-14'),
(12, 'Suresh', 1, 71000, 2, '2023-09-02'),
(13, 'Pooja', 5, 62000, 9, '2020-12-09'),
(14, 'Ramesh', 2, 47000, 3, '2024-03-15'),
(15, 'Jyoti', 3, 60000, 2, '2022-10-17'),
(16, 'Arjun', 4, 92000, 5, '2021-11-05'),
(17, 'Sneha', 1, 88000, 2, '2023-06-25'),
(18, 'Manish', 2, 53000, 3, '2024-04-01'),
(19, 'Komal', 5, 54000, 9, '2023-02-07'),
(20, 'Alok', 1, 76000, 2, '2024-07-22');

SELECT * FROM departments;
SELECT * FROM employees


-- Second Highest Salary
SELECT DISTINCT salary
FROM employees
ORDER BY salary DESC
limit 1 offset 1;

-- Nth Highest Salary
WITH salary_rank AS (
SELECT salary,
DENSE_RANK()OVER(ORDER BY salary DESC)AS rnk
FROM employees
)
SELECT salary
FROM salary_rank
WHERE rnk=2
LIMIT 1;

-- Lowest Salary / Nth Lowest Salary
SELECT MIN(salary)AS min_salary
FROM employees
     -- Using CTE 
WITH salary_rank AS (
SELECT salary,
DENSE_RANK()OVER(ORDER BY salary ASC) AS Rnk
FROM employees
)
SELECT salary
FROM salary_rank
WHERE rnk=1;

-- Duplicate Rows find करना
SELECT name,department_id,COUNT(*)AS total_count
FROM employees
GROUP BY name,department_id
HAving COUNT(*)>1;

-- Duplicate Rows delete करना

WITH CTE AS (
SELECT emp_id, name,department_id,salary,manager_id,hire_date,
ROW_NUMBER()OVER(PARTITION BY name,department_id,salary,manager_id,hire_date ORDER BY emp_id ) AS rnk
FROM employees
)
DELETE FROM employees
WHERE emp_id IN (
SELECT emp_id FROM cte 
WHERE rnk>1);
SELECT * FROM employees

-- Department-wise Highest Salary Employee
SELECT e.department_id,MAX(e.salary) AS MAX_SALARY,d.dept_name
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
GROUP BY e.department_id,d.dept_name
ORDER BY MAX(e.salary) DESC

-- Department-wise Average Salary
SELECT e.department_id,AVG(e.salary)AS AVG_SALARY,d.dept_name
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
GROUP BY e.department_id,d.dept_name
ORDER BY AVG(e.salary) DESC

-- Employees earning more than Department Average
SELECT e.name,e.salary,d.dept_name
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
WHERE e.salary > (
SELECT AVG(salary)AS average_salary
FROM employees 
WHERE department_id=e.department_id
)
ORDER BY e.salary DESC;

-- Employees without Managers
SELECT name,department_id 
FROM employees
WHERE manager_id IS NULL;

-- Employee Hierarchy (Recursive CTE)
WITH RECURSIVE employeeshier AS (
SELECT emp_id,name,manager_id,1 AS level
FROM employees
WHERE manager_id IS NULL

UNION ALL

SELECT e.emp_id,e.name,e.manager_id ,eh.level+1
FROM employees e
INNER JOIN employeeshier eh
ON e.manager_id=eh.emp_id
)
SELECT * 
FROM employeeshier 
ORDER BY level,manager_id;

-- Find all Managers
SELECT  DISTINCT emp_id,name,salary,manager_id
FROM employees 
WHERE emp_id IN (SELECT manager_id FROM employees WHERE manager_id IS NOT NULL)


-- Employees hired in last N days
SELECT name,hire_date
FROM employees
ORDER BY hire_date DESC
LIMIT 1;

-- Top N Employees with Highest Salary
SELECT name,MAX(salary)AS MAX_SALARY
FROM employees
GROUP BY name
ORDER BY MAX(salary) DESC 
LIMIT 3;

-- Count Employees in each Department
SELECT d.dept_name,COUNT(e.emp_id)AS total_employee
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
GROUP BY d.dept_name
ORDER BY COUNT(e.emp_id) DESC;

-- Total Salary Department-wise (SUM)
SELECT SUM(e.salary) AS Total_salary,d.dept_name
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
GROUP BY d.dept_name
ORDER BY SUM(e.salary) DESC 

-- Highest Paid Employee in Company
SELECT e.name,d.dept_name,MAX(e.salary) AS highest_paid
FROM employees e
JOIN departments  d
ON e.department_id=d.dept_id
GROUP BY d.dept_name,e.name
ORDER BY MAX(e.salary) DESC
LIMIT 2;

-- Employees with Same Salary
SELECT e.*
FROM employees e
JOIN (
SELECT salary 
FROM employees 
GROUP BY salary
HAVING COUNT(*)>1
) dept
ON e.salary=dept.salary
ORDER BY e.salary DESC;

-- Join queries (Employees + Departments table)
SELECT e.name, d.dept_name,e.hire_date,e.salary
FROM employees e
JOIN departments d
ON e.department_id=d.dept_id
ORDER BY e.salary DESC
LIMIT 5

-- Aggregation queries (MAX, MIN, AVG, COUNT)
SELECT MAX(salary) AS maximum,
MIN(salary)AS minimum ,
AVG(salary)AS Average,
COUNT(emp_id)AS count_employee
FROM employees
