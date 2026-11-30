CREATE TABLE ch10_departments
AS
SELECT department_id, department_name
  FROM departments;

ALTER TABLE ch10_departments ADD CONSTRAINTS pk_ch10_departments PRIMARY KEY (department_id);

CREATE OR REPLACE PROCEDURE ch10_iud_dep_proc
( p_department_id   IN ch10_departments.department_id%TYPE,
  p_department_name IN ch10_departments.department_name%TYPE,
  p_flag            IN VARCHAR2 )
IS
BEGIN
    IF p_flag = 'I' THEN
        INSERT INTO ch10_departments (department_id, department_name)
        VALUES (p_department_id, p_department_name);

    ELSIF p_flag = 'U' THEN
        UPDATE ch10_departments
           SET department_name = p_department_name
         WHERE department_id   = p_department_id;

    ELSIF p_flag = 'D' THEN
        DELETE ch10_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;
END;
/

EXEC ch10_iud_dep_proc(300, 'Test Dept', 'I');
SELECT * FROM ch10_departments WHERE department_id = 300;

EXEC ch10_iud_dep_proc(300, 'Test Dept Changed', 'U');
SELECT * FROM ch10_departments WHERE department_id = 300;

EXEC ch10_iud_dep_proc(300, NULL, 'D');
SELECT * FROM ch10_departments WHERE department_id = 300;

EXEC ch10_iud_dep_proc (10, '총무기획부', 'I');

CREATE OR REPLACE PROCEDURE ch10_iud_dep_proc
( p_department_id   IN ch10_departments.department_id%TYPE,
  p_department_name IN ch10_departments.department_name%TYPE,
  p_flag            IN VARCHAR2 )
IS
BEGIN
    IF p_flag = 'I' THEN
        INSERT INTO ch10_departments (department_id, department_name)
        VALUES (p_department_id, p_department_name);

    ELSIF p_flag = 'U' THEN
        UPDATE ch10_departments
           SET department_name = p_department_name
         WHERE department_id   = p_department_id;

    ELSIF p_flag = 'D' THEN
        DELETE ch10_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Error: department ' || p_department_id || ' already exists.');
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
END;
/

SET SERVEROUTPUT ON

EXEC ch10_iud_dep_proc (10, '총무기획부', 'I');

CREATE OR REPLACE PROCEDURE ch10_iud_dep_proc
( p_department_id   IN ch10_departments.department_id%TYPE,
  p_department_name IN ch10_departments.department_name%TYPE,
  p_flag            IN VARCHAR2 )
IS
    vn_emp_cnt   NUMBER := 0;
    ex_emp_exist EXCEPTION;
BEGIN
    IF p_flag = 'I' THEN
        INSERT INTO ch10_departments (department_id, department_name)
        VALUES (p_department_id, p_department_name);

    ELSIF p_flag = 'U' THEN
        UPDATE ch10_departments
           SET department_name = p_department_name
         WHERE department_id   = p_department_id;

    ELSIF p_flag = 'D' THEN
        SELECT COUNT(*)
          INTO vn_emp_cnt
          FROM employees
         WHERE department_id = p_department_id;

        IF vn_emp_cnt > 0 THEN
            RAISE ex_emp_exist;
        END IF;

        DELETE ch10_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;

EXCEPTION
    WHEN ex_emp_exist THEN
        DBMS_OUTPUT.PUT_LINE('Department ' || p_department_id || ' has ' || vn_emp_cnt ||
                             ' employees. It cannot be deleted.');
        ROLLBACK;
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Error: department ' || p_department_id || ' already exists.');
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
END;
/

EXEC ch10_iud_dep_proc (60, NULL, 'D');
SELECT * FROM ch10_departments WHERE department_id = 60;

EXEC ch10_iud_dep_proc (300, 'Test Dept', 'I');
EXEC ch10_iud_dep_proc (300, NULL, 'D');
SELECT * FROM ch10_departments WHERE department_id = 300;

CREATE OR REPLACE PROCEDURE ch10_iud_dep_proc
( p_department_id   IN ch10_departments.department_id%TYPE,
  p_department_name IN ch10_departments.department_name%TYPE,
  p_flag            IN VARCHAR2 )
IS
    vn_emp_cnt   NUMBER := 0;
    ex_emp_exist EXCEPTION;
    PRAGMA EXCEPTION_INIT(ex_emp_exist, -20000);
BEGIN
    IF p_flag = 'I' THEN
        INSERT INTO ch10_departments (department_id, department_name)
        VALUES (p_department_id, p_department_name);

    ELSIF p_flag = 'U' THEN
        UPDATE ch10_departments
           SET department_name = p_department_name
         WHERE department_id   = p_department_id;

    ELSIF p_flag = 'D' THEN
        SELECT COUNT(*)
          INTO vn_emp_cnt
          FROM employees
         WHERE department_id = p_department_id;

        IF vn_emp_cnt > 0 THEN
            RAISE ex_emp_exist;
        END IF;

        DELETE ch10_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;

EXCEPTION
    WHEN ex_emp_exist THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE('Department ' || p_department_id || ' has ' || vn_emp_cnt ||
                             ' employees. It cannot be deleted.');
        ROLLBACK;
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Error: department ' || p_department_id || ' already exists.');
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
END;
/

EXEC ch10_iud_dep_proc (60, NULL, 'D');
SELECT * FROM ch10_departments WHERE department_id = 60;

CREATE OR REPLACE PROCEDURE ch10_iud_dep_proc
( p_department_id   IN ch10_departments.department_id%TYPE,
  p_department_name IN ch10_departments.department_name%TYPE,
  p_flag            IN VARCHAR2 )
IS
    vn_emp_cnt   NUMBER := 0;
    ex_emp_exist EXCEPTION;
    PRAGMA EXCEPTION_INIT(ex_emp_exist, -20000);
BEGIN
    IF p_flag = 'I' THEN
        INSERT INTO ch10_departments (department_id, department_name)
        VALUES (p_department_id, p_department_name);

    ELSIF p_flag = 'U' THEN
        UPDATE ch10_departments
           SET department_name = p_department_name
         WHERE department_id   = p_department_id;

    ELSIF p_flag = 'D' THEN
        SELECT COUNT(*)
          INTO vn_emp_cnt
          FROM employees
         WHERE department_id = p_department_id;

        IF vn_emp_cnt > 0 THEN
            RAISE_APPLICATION_ERROR(-20000, 'Department ' || p_department_id || ' has ' ||
                                    vn_emp_cnt || ' employees. It cannot be deleted.');
        END IF;

        DELETE ch10_departments
         WHERE department_id = p_department_id;
    END IF;

    COMMIT;

EXCEPTION
    WHEN ex_emp_exist THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Error: department ' || p_department_id || ' already exists.');
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error code : ' || SQLCODE);
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
        ROLLBACK;
END;
/

EXEC ch10_iud_dep_proc (60, NULL, 'D');
SELECT * FROM ch10_departments WHERE department_id = 60;
