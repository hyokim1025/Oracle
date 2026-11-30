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

SELECT sales_month, country_region, sales_amount
  FROM ( SELECT a.sales_month, c.country_region,
                SUM(a.amount_sold) AS sales_amount,
                RANK() OVER (PARTITION BY a.sales_month
                             ORDER BY SUM(a.amount_sold)) AS rnk
           FROM sales a, customers b, countries c
          WHERE a.cust_id    = b.cust_id
            AND b.country_id = c.country_id
          GROUP BY a.sales_month, c.country_region )
 WHERE rnk = 1
 ORDER BY sales_month;

SELECT region, gubun,
       MAX(CASE WHEN period = '201111' THEN amt || '( ' || pct || '% )' END) AS "201111",
       MAX(CASE WHEN period = '201112' THEN amt || '( ' || pct || '% )' END) AS "201112",
       MAX(CASE WHEN period = '201210' THEN amt || '( ' || pct || '% )' END) AS "201210",
       MAX(CASE WHEN period = '201211' THEN amt || '( ' || pct || '% )' END) AS "201211",
       MAX(CASE WHEN period = '201212' THEN amt || '( ' || pct || '% )' END) AS "201212",
       MAX(CASE WHEN period = '201310' THEN amt || '( ' || pct || '% )' END) AS "201310",
       MAX(CASE WHEN period = '201311' THEN amt || '( ' || pct || '% )' END) AS "201311"
  FROM ( SELECT region, gubun, period,
                SUM(loan_jan_amt) AS amt,
                ROUND(RATIO_TO_REPORT(SUM(loan_jan_amt))
                      OVER (PARTITION BY region, period) * 100) AS pct
           FROM kor_loan_status
          GROUP BY region, gubun, period )
 GROUP BY region, gubun
 ORDER BY region, gubun;
