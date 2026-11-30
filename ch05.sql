SELECT TO_CHAR(hire_date, 'YYYY') AS hire_year,
       COUNT(*) AS emp_count
  FROM employees
 GROUP BY TO_CHAR(hire_date, 'YYYY')
 ORDER BY hire_year;

SELECT period, region, SUM(loan_jan_amt) AS total_loan
  FROM kor_loan_status
 WHERE period LIKE '2012%'
 GROUP BY period, region
 ORDER BY period, region;

SELECT period, gubun, SUM(loan_jan_amt) AS totl_jan
  FROM kor_loan_status
 WHERE period LIKE '2013%'
 GROUP BY period, gubun
UNION ALL
SELECT period, NULL, SUM(loan_jan_amt) AS totl_jan
  FROM kor_loan_status
 WHERE period LIKE '2013%'
 GROUP BY period
 ORDER BY 1, 2;

SELECT period, SUM(loan_jan_amt) AS house_loan, 0 AS etc_loan
  FROM kor_loan_status
 WHERE period = '201311'
   AND gubun = '주택담보대출'
 GROUP BY period
UNION ALL
SELECT period, 0, SUM(loan_jan_amt)
  FROM kor_loan_status
 WHERE period = '201311'
   AND gubun = '기타대출'
 GROUP BY period;
