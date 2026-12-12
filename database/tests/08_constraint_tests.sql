-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 08_constraint_tests.sql (run from the repo folder)
-- Each violation below must be REJECTED; the Oracle error is the evidence.
-- ============================================================
SET ECHO ON LINESIZE 200 PAGESIZE 100 FEEDBACK ON
SPOOL screenshots\08_constraint_tests_output.txt
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT === 1. PRIMARY KEY: duplicate cow_id (expect ORA-00001, pk_cow) ===
INSERT INTO cow (cow_id) SELECT MIN(cow_id) FROM cow;

PROMPT === 2. FOREIGN KEY: lactation for a cow that does not exist (expect ORA-02291, fk_lactation_cow) ===
INSERT INTO lactation (cow_id, begin_date, parity) VALUES (999999999, DATE '2020-01-01', 1);

PROMPT === 3. NOT NULL: THI value missing (expect ORA-01400, THI_VALUE) ===
INSERT INTO thi_daily (thi_date, thi_value) VALUES (DATE '2030-01-01', NULL);

PROMPT === 4. UNIQUE: duplicate feed group name (expect ORA-00001, uq_feed_group_group_name) ===
INSERT INTO feed_group (group_name) SELECT MIN(group_name) FROM feed_group;

PROMPT === 5a. CHECK: milk yield of 500 kg (expect ORA-02290, ck_daily_yield_milk_yield) ===
UPDATE daily_yield SET milk_yield = 500 WHERE ROWNUM = 1;

PROMPT === 5b. CHECK: ration ends before it starts (expect ORA-02290, ck_ration_end_date) ===
UPDATE ration SET end_date = start_date - 1 WHERE ration_id = 'a1';

PROMPT === 6. DEFAULT: created_on is filled automatically ===
INSERT INTO cow (cow_id) VALUES (999999001);
SELECT cow_id, created_on FROM cow WHERE cow_id = 999999001;
ROLLBACK;

PROMPT === Constraint status summary (all must be ENABLED / VALIDATED) ===
SELECT status, validated, COUNT(*) AS constraints FROM user_constraints
WHERE constraint_type <> 'O' GROUP BY status, validated;
SPOOL OFF