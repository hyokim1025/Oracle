CREATE OR REPLACE PROCEDURE my_dep_hier_proc
IS
    PROCEDURE print_dept ( p_parent_id IN NUMBER, p_level IN NUMBER )
    IS
        CURSOR c_dept ( cp_parent_id NUMBER ) IS
            SELECT department_id, department_name
              FROM departments
             WHERE ( cp_parent_id IS NULL AND parent_id IS NULL )
                OR parent_id = cp_parent_id;
    BEGIN
        FOR rec IN c_dept(p_parent_id)
        LOOP
            DBMS_OUTPUT.PUT_LINE(RPAD(rec.department_id, 6) ||
                                 RPAD(LPAD(' ', 3 * (p_level - 1)) || rec.department_name, 40) ||
                                 p_level);

            print_dept(rec.department_id, p_level + 1);
        END LOOP;
    END;
BEGIN
    print_dept(NULL, 1);
END;
/

SET SERVEROUTPUT ON

EXEC my_dep_hier_proc;

DECLARE
    TYPE va_email IS TABLE OF employees.email%TYPE
        INDEX BY VARCHAR2(80);

    va_emp  va_email;
    vs_name VARCHAR2(80);
BEGIN
    FOR rec IN ( SELECT emp_name, email
                   FROM employees )
    LOOP
        va_emp(rec.emp_name) := rec.email;
    END LOOP;

    vs_name := va_emp.FIRST;

    WHILE vs_name IS NOT NULL
    LOOP
        DBMS_OUTPUT.PUT_LINE(RPAD(vs_name, 25) || va_emp(vs_name));
        vs_name := va_emp.NEXT(vs_name);
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('count : ' || va_emp.COUNT);
END;
/

CREATE OR REPLACE TYPE nt_ch11_emp IS TABLE OF VARCHAR2(80);
/

SELECT type_name, typecode
  FROM user_types
 WHERE type_name = 'NT_CH11_EMP';

DECLARE
    nt_emp nt_ch11_emp := nt_ch11_emp();
BEGIN
    FOR rec IN ( SELECT emp_name
                   FROM employees
                  WHERE department_id = 60 )
    LOOP
        nt_emp.EXTEND;
        nt_emp(nt_emp.COUNT) := rec.emp_name;
    END LOOP;

    FOR i IN 1..nt_emp.COUNT
    LOOP
        DBMS_OUTPUT.PUT_LINE(i || ' : ' || nt_emp(i));
    END LOOP;
END;
/

CREATE OR REPLACE PROCEDURE ch11_dep_emp_proc ( p_department_id IN departments.department_id%TYPE )
IS
    TYPE emp_rec IS RECORD (
        employee_id     employees.employee_id%TYPE,
        emp_name        employees.emp_name%TYPE,
        department_name departments.department_name%TYPE );

    TYPE nt_emp_type IS TABLE OF emp_rec;

    nt_emp nt_emp_type;
BEGIN
    SELECT a.employee_id, a.emp_name, b.department_name
      BULK COLLECT INTO nt_emp
      FROM employees a, departments b
     WHERE a.department_id = b.department_id
       AND a.department_id = p_department_id
     ORDER BY a.employee_id;

    FOR i IN 1..nt_emp.COUNT
    LOOP
        DBMS_OUTPUT.PUT_LINE(nt_emp(i).employee_id || ' / ' ||
                             nt_emp(i).emp_name    || ' / ' ||
                             nt_emp(i).department_name);
    END LOOP;
END;
/

EXEC ch11_dep_emp_proc(60);
