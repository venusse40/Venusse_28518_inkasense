-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: run_all.sql: builds every Phase V object in order and proves each one compiled
-- ============================================================
SET SQLBLANKLINES ON SERVEROUTPUT ON LINESIZE 200 PAGESIZE 100
@plsql\00_support_tables.sql
@plsql\functions\01_fn_get_config.sql
@plsql\functions\02_fn_get_thi.sql
@plsql\functions\03_fn_is_heat_stress.sql
@plsql\functions\04_fn_is_valid_yield.sql
@plsql\functions\05_fn_cow_avg_yield.sql
@plsql\procedures\06_prc_add_cow.sql
@plsql\procedures\07_prc_start_lactation.sql
@plsql\procedures\08_prc_record_milk_yield.sql
@plsql\procedures\09_prc_register_new_cow.sql
@plsql\packages\10_pkg_yield_alerts.sql

COLUMN object_name FORMAT A25
SELECT object_name, object_type, status FROM user_objects
WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
ORDER BY object_type, object_name;
PROMPT Compile errors (expect no rows):
SELECT name, type, line, text FROM user_errors;
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;