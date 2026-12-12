-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 06_clean.sql
-- Cleans the staging tables (text) and logs rows changed per step in CLEAN_LOG.
-- Rejected rows are kept in STG_REJECT, not silently lost.
-- ============================================================
SET SERVEROUTPUT ON LINESIZE 200 PAGESIZE 100
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

BEGIN EXECUTE IMMEDIATE 'DROP TABLE clean_log PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE stg_reject PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

CREATE TABLE clean_log (
  step_no      NUMBER,
  table_name   VARCHAR2(30),
  step_name    VARCHAR2(80),
  rows_changed NUMBER,
  logged_at    DATE DEFAULT SYSDATE
) TABLESPACE inkasense_data;

CREATE TABLE stg_reject (
  table_name VARCHAR2(30),
  row_text   VARCHAR2(400),
  reason     VARCHAR2(80)
) TABLESPACE inkasense_data;

DECLARE
  v_step NUMBER := 0;
  v_n    NUMBER;

  PROCEDURE log_step (p_table IN VARCHAR2, p_name IN VARCHAR2, p_rows IN NUMBER) IS
  BEGIN
    v_step := v_step + 1;
    INSERT INTO clean_log (step_no, table_name, step_name, rows_changed)
    VALUES (v_step, p_table, p_name, p_rows);
  END log_step;
BEGIN
  -- 1. Trim spaces in every text column of every staging table
  FOR t IN (SELECT table_name FROM user_tables
            WHERE table_name LIKE 'STG\_%' ESCAPE '\' AND table_name <> 'STG_REJECT'
            ORDER BY table_name) LOOP
    v_n := 0;
    FOR c IN (SELECT column_name FROM user_tab_columns WHERE table_name = t.table_name) LOOP
      EXECUTE IMMEDIATE 'UPDATE ' || t.table_name || ' SET ' || c.column_name ||
                        ' = TRIM(' || c.column_name || ') WHERE ' || c.column_name ||
                        ' <> TRIM(' || c.column_name || ')';
      v_n := v_n + SQL%ROWCOUNT;
    END LOOP;
    log_step(t.table_name, 'Trim spaces (all columns)', v_n);
  END LOOP;

  -- 2. Remove fully blank rows
  DELETE FROM stg_yield WHERE uid_txt IS NULL AND time_txt IS NULL AND yield_txt IS NULL;
  log_step('STG_YIELD', 'Delete fully blank rows', SQL%ROWCOUNT);

  -- 3. Reject rows whose cow id is not numeric (kept in STG_REJECT)
  FOR t IN (SELECT column_value AS tn
            FROM TABLE(sys.odcivarchar2list('STG_LACTATION', 'STG_DISEASE', 'STG_YIELD'))) LOOP
    EXECUTE IMMEDIATE 'INSERT INTO stg_reject SELECT ''' || t.tn ||
                      ''', uid_txt, ''uid not numeric'' FROM ' || t.tn ||
                      ' WHERE VALIDATE_CONVERSION(uid_txt AS NUMBER) = 0';
    v_n := SQL%ROWCOUNT;
    EXECUTE IMMEDIATE 'DELETE FROM ' || t.tn ||
                      ' WHERE VALIDATE_CONVERSION(uid_txt AS NUMBER) = 0';
    log_step(t.tn, 'Reject rows with non-numeric uid', v_n);
  END LOOP;

  -- 4. Convert dates to one format (YYYY-MM-DD text), so TO_DATE works the same everywhere
  UPDATE stg_lactation SET begin_txt = TO_CHAR(TO_DATE(begin_txt, 'YYYY/MM/DD'), 'YYYY-MM-DD')
  WHERE NOT REGEXP_LIKE(begin_txt, '^\d{4}-\d{2}-\d{2}$');
  log_step('STG_LACTATION', 'Normalise begin date to YYYY-MM-DD', SQL%ROWCOUNT);

  UPDATE stg_thi SET time_txt = TO_CHAR(TO_DATE(time_txt, 'YYYY/MM/DD'), 'YYYY-MM-DD')
  WHERE NOT REGEXP_LIKE(time_txt, '^\d{4}-\d{2}-\d{2}$');
  log_step('STG_THI', 'Normalise date to YYYY-MM-DD', SQL%ROWCOUNT);

  UPDATE stg_yield SET time_txt = TO_CHAR(TO_DATE(time_txt, 'YYYY/MM/DD'), 'YYYY-MM-DD')
  WHERE NOT REGEXP_LIKE(time_txt, '^\d{4}-\d{2}-\d{2}$');
  log_step('STG_YIELD', 'Normalise date to YYYY-MM-DD', SQL%ROWCOUNT);

  UPDATE stg_disease SET day_txt = SUBSTR(day_txt, 1, 10) WHERE LENGTH(day_txt) > 10;
  log_step('STG_DISEASE', 'Cut time part off day (keep YYYY-MM-DD)', SQL%ROWCOUNT);

  UPDATE stg_formula SET start_txt = SUBSTR(start_txt, 1, 10), end_txt = SUBSTR(end_txt, 1, 10)
  WHERE LENGTH(start_txt) > 10 OR LENGTH(end_txt) > 10;
  log_step('STG_FORMULA', 'Cut time part off start/end dates', SQL%ROWCOUNT);

  -- 5. Merge spelling variants of the feed group names (spaces, capitalisation)
  UPDATE stg_formula
  SET group_txt = UPPER(SUBSTR(REGEXP_REPLACE(group_txt, '\s+', ' '), 1, 1)) ||
                  LOWER(SUBSTR(REGEXP_REPLACE(group_txt, '\s+', ' '), 2))
  WHERE group_txt <> UPPER(SUBSTR(REGEXP_REPLACE(group_txt, '\s+', ' '), 1, 1)) ||
                     LOWER(SUBSTR(REGEXP_REPLACE(group_txt, '\s+', ' '), 2));
  log_step('STG_FORMULA', 'Merge feed group spelling variants', SQL%ROWCOUNT);

  -- 6. Remove exact duplicate rows (keep one)
  DELETE FROM stg_yield WHERE ROWID IN (
    SELECT rid FROM (SELECT ROWID AS rid,
           ROW_NUMBER() OVER (PARTITION BY uid_txt, time_txt, yield_txt ORDER BY ROWID) AS rn
           FROM stg_yield) WHERE rn > 1);
  log_step('STG_YIELD', 'Remove exact duplicate rows', SQL%ROWCOUNT);

  DELETE FROM stg_lactation WHERE ROWID IN (
    SELECT rid FROM (SELECT ROWID AS rid,
           ROW_NUMBER() OVER (PARTITION BY uid_txt, begin_txt ORDER BY ROWID) AS rn
           FROM stg_lactation) WHERE rn > 1);
  log_step('STG_LACTATION', 'Remove duplicate (cow, begin date) rows', SQL%ROWCOUNT);

  DELETE FROM stg_disease WHERE ROWID IN (
    SELECT rid FROM (SELECT ROWID AS rid,
           ROW_NUMBER() OVER (PARTITION BY uid_txt, day_txt ORDER BY ROWID) AS rn
           FROM stg_disease) WHERE rn > 1);
  log_step('STG_DISEASE', 'Remove duplicate (cow, day) rows', SQL%ROWCOUNT);

  -- 7. Reject yields that are not numbers or outside 0.1 - 200 kg
  INSERT INTO stg_reject
  SELECT 'STG_YIELD', uid_txt || ',' || time_txt || ',' || yield_txt, 'yield invalid or out of range'
  FROM stg_yield
  WHERE VALIDATE_CONVERSION(yield_txt AS NUMBER) = 0
     OR (CASE WHEN VALIDATE_CONVERSION(yield_txt AS NUMBER) = 1
              THEN TO_NUMBER(yield_txt) END) NOT BETWEEN 0.1 AND 200;
  v_n := SQL%ROWCOUNT;
  DELETE FROM stg_yield
  WHERE VALIDATE_CONVERSION(yield_txt AS NUMBER) = 0
     OR (CASE WHEN VALIDATE_CONVERSION(yield_txt AS NUMBER) = 1
              THEN TO_NUMBER(yield_txt) END) NOT BETWEEN 0.1 AND 200;
  log_step('STG_YIELD', 'Reject invalid / out-of-range yield', v_n);

  COMMIT;
END;
/

COLUMN table_name FORMAT A15
COLUMN step_name FORMAT A45
SELECT step_no, table_name, step_name, rows_changed FROM clean_log ORDER BY step_no;

SELECT 'stg_lactation' AS tbl, COUNT(*) AS rows_left FROM stg_lactation UNION ALL
SELECT 'stg_thi', COUNT(*) FROM stg_thi UNION ALL
SELECT 'stg_disease', COUNT(*) FROM stg_disease UNION ALL
SELECT 'stg_formula', COUNT(*) FROM stg_formula UNION ALL
SELECT 'stg_yield', COUNT(*) FROM stg_yield UNION ALL
SELECT 'stg_reject', COUNT(*) FROM stg_reject;

SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_time FROM dual;