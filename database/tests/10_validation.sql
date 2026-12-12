-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 10_validation.sql (run from the repo folder)
-- ============================================================
SET ECHO OFF LINESIZE 200 PAGESIZE 100 FEEDBACK ON
COLUMN tbl FORMAT A15
COLUMN fk FORMAT A25
SPOOL screenshots\10_validation_output.txt
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT === 1. Row counts: staging vs tables ===
-- disease: 55 rows with a non-numeric uid were rejected into stg_reject (see clean_log).
SELECT 'lactation' AS tbl, (SELECT COUNT(*) FROM stg_lactation) AS staging, (SELECT COUNT(*) FROM lactation) AS table_rows FROM dual UNION ALL
SELECT 'thi_daily', (SELECT COUNT(*) FROM stg_thi), (SELECT COUNT(*) FROM thi_daily) FROM dual UNION ALL
SELECT 'disease_event', (SELECT COUNT(*) FROM stg_disease), (SELECT COUNT(*) FROM disease_event) FROM dual UNION ALL
SELECT 'ration', (SELECT COUNT(*) FROM stg_formula), (SELECT COUNT(*) FROM ration) FROM dual UNION ALL
SELECT 'daily_yield', (SELECT COUNT(*) FROM stg_yield), (SELECT COUNT(*) FROM daily_yield) FROM dual UNION ALL
SELECT 'feed_group (distinct)', (SELECT COUNT(DISTINCT group_txt) FROM stg_formula), (SELECT COUNT(*) FROM feed_group) FROM dual UNION ALL
SELECT 'cow (distinct uid)',
       (SELECT COUNT(*) FROM (SELECT uid_txt FROM stg_lactation UNION SELECT uid_txt FROM stg_disease UNION SELECT uid_txt FROM stg_yield)),
       (SELECT COUNT(*) FROM cow) FROM dual;

PROMPT === 2. Orphan check (every value must be 0) ===
SELECT 'lactation -> cow' AS fk, COUNT(*) AS orphans FROM lactation l
 WHERE NOT EXISTS (SELECT 1 FROM cow c WHERE c.cow_id = l.cow_id) UNION ALL
SELECT 'disease_event -> cow', COUNT(*) FROM disease_event d
 WHERE NOT EXISTS (SELECT 1 FROM cow c WHERE c.cow_id = d.cow_id) UNION ALL
SELECT 'daily_yield -> cow', COUNT(*) FROM daily_yield y
 WHERE NOT EXISTS (SELECT 1 FROM cow c WHERE c.cow_id = y.cow_id) UNION ALL
SELECT 'daily_yield -> thi_daily', COUNT(*) FROM daily_yield y
 WHERE NOT EXISTS (SELECT 1 FROM thi_daily t WHERE t.thi_date = y.yield_date) UNION ALL
SELECT 'ration -> feed_group', COUNT(*) FROM ration r
 WHERE r.group_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM feed_group g WHERE g.group_id = r.group_id);

PROMPT === 3. Constraints: status summary and anything NOT enabled / validated (expect no rows) ===
SELECT status, validated, COUNT(*) AS constraints FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status, validated;
SELECT constraint_name, table_name, status, validated FROM user_constraints
WHERE constraint_type <> 'O' AND (status <> 'ENABLED' OR validated <> 'VALIDATED');
SPOOL OFF