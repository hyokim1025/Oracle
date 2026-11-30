CREATE OR REPLACE PACKAGE hr_pkg2 IS
    FUNCTION fn_get_dep_name ( p_department_id IN NUMBER )
    RETURN VARCHAR2;

    PROCEDURE new_dep_proc ( p_department_id   IN NUMBER,
                             p_department_name IN VARCHAR2,
                             p_parent_id       IN NUMBER );

    PROCEDURE del_dep_proc ( p_department_id IN NUMBER );
END hr_pkg2;
/

CREATE OR REPLACE PACKAGE BODY hr_pkg2 IS
    FUNCTION fn_get_dep_name ( p_department_id IN NUMBER )
    RETURN VARCHAR2
    IS
        vs_dep_name departments.department_name%TYPE;
    BEGIN
        SELECT department_name
          INTO vs_dep_name
          FROM departments
         WHERE department_id = p_department_id;

        RETURN vs_dep_name;
    END fn_get_dep_name;

    PROCEDURE new_dep_proc ( p_department_id   IN NUMBER,
                             p_department_name IN VARCHAR2,
                             p_parent_id       IN NUMBER )
    IS
    BEGIN
        INSERT INTO departments (department_id, department_name, parent_id,
                                 create_date, update_date)
        VALUES (p_department_id, p_department_name, p_parent_id,
                SYSDATE, SYSDATE);

        COMMIT;
    END new_dep_proc;

    PROCEDURE del_dep_proc ( p_department_id IN NUMBER )
    IS
        vn_emp_cnt NUMBER := 0;
    BEGIN
        SELECT COUNT(*)
          INTO vn_emp_cnt
          FROM employees
         WHERE department_id = p_department_id;

        IF vn_emp_cnt > 0 THEN
            DBMS_OUTPUT.PUT_LINE('Department ' || p_department_id || ' has ' || vn_emp_cnt ||
                                 ' employees. It cannot be deleted.');
            RETURN;
        END IF;

        DELETE departments
         WHERE department_id = p_department_id;

        COMMIT;

        DBMS_OUTPUT.PUT_LINE('Department ' || p_department_id || ' was deleted.');
    END del_dep_proc;
END hr_pkg2;
/

SET SERVEROUTPUT ON

SELECT hr_pkg2.fn_get_dep_name(60) AS dep_name FROM dual;

EXEC hr_pkg2.new_dep_proc(300, 'Test Dept', 10);
SELECT hr_pkg2.fn_get_dep_name(300) AS dep_name FROM dual;

EXEC hr_pkg2.del_dep_proc(60);
EXEC hr_pkg2.del_dep_proc(300);
SELECT * FROM departments WHERE department_id IN (60, 300);

CREATE OR REPLACE PACKAGE ch12_seq_pkg IS
    FUNCTION get_nextval RETURN NUMBER;
END ch12_seq_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_seq_pkg IS
    gn_seq NUMBER := 0;

    FUNCTION get_nextval RETURN NUMBER
    IS
    BEGIN
        gn_seq := gn_seq + 1;
        RETURN gn_seq;
    END get_nextval;
END ch12_seq_pkg;
/

SELECT ch12_seq_pkg.get_nextval AS nextval FROM dual;
SELECT ch12_seq_pkg.get_nextval AS nextval FROM dual;
SELECT ch12_seq_pkg.get_nextval AS nextval FROM dual;

CREATE OR REPLACE PACKAGE ch12_exacur_pkg IS
    CURSOR pc_depname_cur ( dep_id IN departments.department_id%TYPE )
        RETURN departments%ROWTYPE;

    PROCEDURE dep_info_proc ( p_dep_id IN departments.department_id%TYPE );
END ch12_exacur_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_exacur_pkg IS
    CURSOR pc_depname_cur ( dep_id IN departments.department_id%TYPE )
        RETURN departments%ROWTYPE
    IS
        SELECT *
          FROM departments
         WHERE department_id = dep_id;

    PROCEDURE dep_info_proc ( p_dep_id IN departments.department_id%TYPE )
    IS
        vr_dep departments%ROWTYPE;
    BEGIN
        IF pc_depname_cur%ISOPEN THEN
            DBMS_OUTPUT.PUT_LINE('Cursor was already open. Closing it first.');
            CLOSE pc_depname_cur;
        END IF;

        OPEN pc_depname_cur(p_dep_id);

        LOOP
            FETCH pc_depname_cur INTO vr_dep;
            EXIT WHEN pc_depname_cur%NOTFOUND;

            DBMS_OUTPUT.PUT_LINE(vr_dep.department_id || ' / ' ||
                                 vr_dep.department_name || ' / ' ||
                                 vr_dep.parent_id);
        END LOOP;

        CLOSE pc_depname_cur;
    END dep_info_proc;
END ch12_exacur_pkg;
/

EXEC ch12_exacur_pkg.dep_info_proc(60);
EXEC ch12_exacur_pkg.dep_info_proc(90);

BEGIN
    OPEN ch12_exacur_pkg.pc_depname_cur(10);
END;
/

EXEC ch12_exacur_pkg.dep_info_proc(100);

CREATE OR REPLACE PACKAGE ch12_dep_hier_pkg IS
    FUNCTION get_dep_hierarchy ( p_department_id IN NUMBER )
    RETURN VARCHAR2;

    FUNCTION get_dep_hierarchy ( p_department_id IN NUMBER,
                                 p_parent_id     IN NUMBER )
    RETURN VARCHAR2;
END ch12_dep_hier_pkg;
/

CREATE OR REPLACE PACKAGE BODY ch12_dep_hier_pkg IS
    FUNCTION get_dep_hierarchy ( p_department_id IN NUMBER )
    RETURN VARCHAR2
    IS
        vs_result VARCHAR2(4000);
    BEGIN
        SELECT department_id || ' ' || department_name
          INTO vs_result
          FROM departments
         WHERE department_id = p_department_id;

        RETURN vs_result;
    END get_dep_hierarchy;

    FUNCTION get_dep_hierarchy ( p_department_id IN NUMBER,
                                 p_parent_id     IN NUMBER )
    RETURN VARCHAR2
    IS
        vs_result VARCHAR2(4000);
    BEGIN
        vs_result := get_dep_hierarchy(p_department_id);

        FOR rec IN ( SELECT department_id, department_name, LEVEL AS lvl
                       FROM departments
                      START WITH parent_id = p_parent_id
                    CONNECT BY PRIOR department_id = parent_id )
        LOOP
            vs_result := vs_result || CHR(10) || '  ' ||
                         LPAD(' ', 3 * (rec.lvl - 1)) ||
                         rec.department_id || ' ' || rec.department_name;
        END LOOP;

        RETURN vs_result;
    END get_dep_hierarchy;
END ch12_dep_hier_pkg;
/

BEGIN
    DBMS_OUTPUT.PUT_LINE('[1] get_dep_hierarchy(60)');
    DBMS_OUTPUT.PUT_LINE(ch12_dep_hier_pkg.get_dep_hierarchy(60));
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('[2] get_dep_hierarchy(60, 90)');
    DBMS_OUTPUT.PUT_LINE(ch12_dep_hier_pkg.get_dep_hierarchy(60, 90));
END;
/

SET LONG 100000

SELECT DBMS_METADATA.GET_DDL('PACKAGE_SPEC', 'DBMS_OUTPUT', 'SYS') AS ddl
  FROM dual;
