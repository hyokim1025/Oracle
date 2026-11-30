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
