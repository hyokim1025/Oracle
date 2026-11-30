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
