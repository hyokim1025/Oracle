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
