SELECT a.employee_id, a.emp_name, c.job_title,
       b.start_date, b.end_date, d.department_name
  FROM employees a, job_history b, jobs c, departments d
 WHERE a.employee_id   = b.employee_id
   AND b.job_id        = c.job_id
   AND b.department_id = d.department_id
   AND a.employee_id   = 101
 ORDER BY b.start_date;

SELECT a.department_id, a.department_name
  FROM departments a
 INNER JOIN employees b
    ON a.department_id = b.department_id
 WHERE b.salary > 3000
 ORDER BY a.department_name;

SELECT a.department_id, a.department_name
  FROM departments a
 WHERE a.department_id IN ( SELECT b.department_id
                              FROM job_history b );
