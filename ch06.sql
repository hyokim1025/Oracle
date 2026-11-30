SELECT a.employee_id, a.emp_name, c.job_title,
       b.start_date, b.end_date, d.department_name
  FROM employees a, job_history b, jobs c, departments d
 WHERE a.employee_id   = b.employee_id
   AND b.job_id        = c.job_id
   AND b.department_id = d.department_id
   AND a.employee_id   = 101
 ORDER BY b.start_date;
