SELECT department_id,
       SUBSTR(MAX(SYS_CONNECT_BY_PATH(emp_name, ',')), 2) AS empnames
  FROM ( SELECT department_id, emp_name,
                ROW_NUMBER() OVER (PARTITION BY department_id
                                   ORDER BY emp_name) AS rn
           FROM employees
          WHERE department_id IS NOT NULL )
 START WITH rn = 1
CONNECT BY PRIOR rn = rn - 1
       AND PRIOR department_id = department_id
 GROUP BY department_id
 ORDER BY department_id;

SELECT employee_id, emp_name, hire_date,
       LEAD(hire_date) OVER (ORDER BY hire_date) AS retire_date
  FROM employees
 WHERE job_id = 'SH_CLERK'
 ORDER BY hire_date;

SELECT TRUNC(EXTRACT(YEAR FROM SYSDATE) - b.cust_year_of_birth, -1) || 's' AS age_group,
       SUM(a.amount_sold) AS sales_amount
  FROM sales a, customers b
 WHERE a.cust_id = b.cust_id
   AND a.sales_month = '200112'
 GROUP BY TRUNC(EXTRACT(YEAR FROM SYSDATE) - b.cust_year_of_birth, -1)
 ORDER BY TRUNC(EXTRACT(YEAR FROM SYSDATE) - b.cust_year_of_birth, -1);
