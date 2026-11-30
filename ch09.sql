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
