CREATE OR REPLACE FUNCTION my_initcap ( ps_str IN VARCHAR2 )
RETURN VARCHAR2
IS
    vs_result VARCHAR2(4000);
    vs_char   VARCHAR2(1);
BEGIN
    FOR i IN 1..NVL(LENGTH(ps_str), 0)
    LOOP
        vs_char := SUBSTR(ps_str, i, 1);

        IF i = 1 OR SUBSTR(ps_str, i - 1, 1) = ' ' THEN
            vs_result := vs_result || UPPER(vs_char);
        ELSE
            vs_result := vs_result || LOWER(vs_char);
        END IF;
    END LOOP;

    RETURN vs_result;
END;
/

SELECT my_initcap('hello oracle world') AS my_initcap,
       INITCAP('hello oracle world')    AS initcap
  FROM dual;

CREATE OR REPLACE FUNCTION my_last_day ( ps_date IN VARCHAR2 )
RETURN VARCHAR2
IS
    vd_first_day DATE;
BEGIN
    vd_first_day := TRUNC(TO_DATE(ps_date, 'YYYYMMDD'), 'MM');

    RETURN TO_CHAR(ADD_MONTHS(vd_first_day, 1) - 1, 'YYYYMMDD');
END;
/

SELECT my_last_day('20261130') AS my_last_day1,
       my_last_day('20240215') AS my_last_day2,
       TO_CHAR(LAST_DAY(TO_DATE('20240215', 'YYYYMMDD')), 'YYYYMMDD') AS last_day2
  FROM dual;

CREATE TABLE ch09_dept (
       DEPARTMENT_ID    NUMBER,
       DEPARTMENT_NAME  VARCHAR2(100),
       LEVELS           NUMBER );

CREATE OR REPLACE PROCEDURE my_hier_dept_proc
IS
BEGIN
    DELETE ch09_dept;

    INSERT INTO ch09_dept (department_id, department_name, levels)
    SELECT department_id,
           LPAD(' ', 3 * (LEVEL - 1)) || department_name,
           LEVEL
      FROM departments
     START WITH parent_id IS NULL
   CONNECT BY PRIOR department_id = parent_id;

    COMMIT;
END;
/

EXEC my_hier_dept_proc;

SELECT *
  FROM ch09_dept;

CREATE OR REPLACE PROCEDURE my_new_job_proc2
( p_job_id    IN JOBS.JOB_ID%TYPE,
  p_job_title IN JOBS.JOB_TITLE%TYPE,
  p_min_sal   IN JOBS.MIN_SALARY%TYPE,
  p_max_sal   IN JOBS.MAX_SALARY%TYPE )
IS
BEGIN
    MERGE INTO jobs a
    USING ( SELECT p_job_id AS job_id FROM dual ) b
       ON ( a.job_id = b.job_id )
     WHEN MATCHED THEN
          UPDATE SET a.job_title   = p_job_title,
                     a.min_salary  = p_min_sal,
                     a.max_salary  = p_max_sal,
                     a.update_date = SYSDATE
     WHEN NOT MATCHED THEN
          INSERT ( a.job_id, a.job_title, a.min_salary, a.max_salary,
                   a.create_date, a.update_date )
          VALUES ( p_job_id, p_job_title, p_min_sal, p_max_sal,
                   SYSDATE, SYSDATE );

    COMMIT;
END;
/

EXEC my_new_job_proc2('SM_JOB1', 'Sample JOB1', 1000, 5000);

SELECT * FROM jobs WHERE job_id = 'SM_JOB1';

EXEC my_new_job_proc2('SM_JOB1', 'Sample JOB1 Changed', 2000, 6000);

SELECT * FROM jobs WHERE job_id = 'SM_JOB1';

CREATE TABLE ch09_departments AS
SELECT DEPARTMENT_ID, DEPARTMENT_NAME, PARENT_ID
  FROM DEPARTMENTS;

CREATE OR REPLACE PROCEDURE my_dept_manage_proc
( p_department_id   IN ch09_departments.department_id%TYPE,
  p_department_name IN ch09_departments.department_name%TYPE,
  p_parent_id       IN ch09_departments.parent_id%TYPE,
  p_flag            IN VARCHAR2 )
IS
    vn_emp_cnt NUMBER := 0;
BEGIN
    IF p_flag = 'upsert' THEN
        MERGE INTO ch09_departments a
        USING ( SELECT p_department_id AS department_id FROM dual ) b
           ON ( a.department_id = b.department_id )
         WHEN MATCHED THEN
              UPDATE SET a.department_name = p_department_name,
                         a.parent_id       = p_parent_id
         WHEN NOT MATCHED THEN
              INSERT ( a.department_id, a.department_name, a.parent_id )
              VALUES ( p_department_id, p_department_name, p_parent_id );

    ELSIF p_flag = 'delete' THEN
        SELECT COUNT(*)
          INTO vn_emp_cnt
          FROM employees
         WHERE department_id = p_department_id;

        IF vn_emp_cnt > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Warning: department ' || p_department_id ||
                                 ' has ' || vn_emp_cnt || ' employees. Not deleted.');
            RETURN;
        END IF;

        DELETE ch09_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;
END;
/

SET SERVEROUTPUT ON

EXEC my_dept_manage_proc(300, 'Test Dept', 10, 'upsert');
SELECT * FROM ch09_departments WHERE department_id = 300;

EXEC my_dept_manage_proc(300, 'Test Dept Changed', 20, 'upsert');
SELECT * FROM ch09_departments WHERE department_id = 300;

EXEC my_dept_manage_proc(60, NULL, NULL, 'delete');
SELECT * FROM ch09_departments WHERE department_id = 60;

EXEC my_dept_manage_proc(300, NULL, NULL, 'delete');
SELECT * FROM ch09_departments WHERE department_id = 300;
