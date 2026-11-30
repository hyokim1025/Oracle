SELECT employee_id, emp_name, phone_number,
       '(02)' || SUBSTR(phone_number, 4) AS new_phone_number
  FROM employees;

SELECT employee_id AS emp_id,
       emp_name    AS emp_name,
       hire_date   AS hire_date,
       TRUNC(MONTHS_BETWEEN(SYSDATE, hire_date) / 12) AS years_of_service
  FROM employees
 WHERE MONTHS_BETWEEN(SYSDATE, hire_date) / 12 >= 10
 ORDER BY years_of_service DESC, hire_date;

SELECT cust_id, cust_name, cust_main_phone_number,
       REPLACE(cust_main_phone_number, '-', '/') AS new_phone_number
  FROM customers;

SELECT cust_id, cust_name, cust_main_phone_number,
       TRANSLATE(cust_main_phone_number, '0123456789', 'qwertyuiop') AS encrypted_phone
  FROM customers;

SELECT cust_id, cust_name, cust_year_of_birth,
       EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth AS age,
       DECODE(TRUNC(EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth, -1),
              30, '30s',
              40, '40s',
              50, '50s',
                  'Others') AS age_group
  FROM customers;

SELECT cust_id, cust_name, cust_year_of_birth,
       EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth AS age,
       CASE WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 20  THEN '10s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 30  THEN '20s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 40  THEN '30s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 50  THEN '40s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 60  THEN '50s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 70  THEN '60s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 80  THEN '70s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 90  THEN '80s'
            WHEN EXTRACT(YEAR FROM SYSDATE) - cust_year_of_birth < 100 THEN '90s'
            ELSE '100s'
       END AS age_group
  FROM customers;
