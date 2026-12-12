-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: index_plan_comparison.sql
-- Query: cows in their 11th lactation. Plan before and after creating idx_lactation_parity.
-- ============================================================
SET LINESIZE 200 PAGESIZE 100
SPOOL screenshots\12_index_plan_output.txt
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

BEGIN EXECUTE IMMEDIATE 'DROP INDEX idx_lactation_parity'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'LACTATION', method_opt => 'FOR ALL COLUMNS SIZE 254');

PROMPT === BEFORE: no index on parity ===
EXPLAIN PLAN SET STATEMENT_ID = 'lac_before' FOR
  SELECT lactation_id, cow_id, begin_date FROM lactation WHERE parity = 11;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'lac_before', 'BASIC +COST'));

CREATE INDEX idx_lactation_parity ON lactation (parity) TABLESPACE inkasense_idx;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'LACTATION', method_opt => 'FOR ALL COLUMNS SIZE 254', cascade => TRUE);

PROMPT === AFTER: idx_lactation_parity created ===
EXPLAIN PLAN SET STATEMENT_ID = 'lac_after' FOR
  SELECT lactation_id, cow_id, begin_date FROM lactation WHERE parity = 11;
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'lac_after', 'BASIC +COST'));
SPOOL OFF