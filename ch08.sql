SET SERVEROUTPUT ON

DECLARE
    vn_dan NUMBER := 3;
BEGIN
    FOR i IN 1..9
    LOOP
        DBMS_OUTPUT.PUT_LINE(vn_dan || ' * ' || i || ' = ' || vn_dan * i);
    END LOOP;
END;
/

DECLARE
    vs_emp_name employees.emp_name%TYPE;
    vs_email    employees.email%TYPE;
BEGIN
    SELECT emp_name, email
      INTO vs_emp_name, vs_email
      FROM employees
     WHERE employee_id = 201;

    DBMS_OUTPUT.PUT_LINE('emp_name : ' || vs_emp_name);
    DBMS_OUTPUT.PUT_LINE('email    : ' || vs_email);
END;
/
