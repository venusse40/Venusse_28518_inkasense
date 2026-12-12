-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 09_cascade_tests.sql (run from the repo folder)
-- Key updates: Oracle has no ON UPDATE CASCADE. A key (cow_id) is never updated in place.
-- If a key must change: insert the new parent, update the children to it, then delete the old
-- parent, all in one transaction. Surrogate keys (lactation_id, group_id) never change.
-- Deferrable constraints are the other option.
-- ============================================================
SET ECHO ON LINESIZE 200 PAGESIZE 100 FEEDBACK ON
SPOOL screenshots\09_cascade_tests_output.txt
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;
VARIABLE gid NUMBER

PROMPT === A. ON DELETE CASCADE: deleting a cow deletes its lactations and disease events ===
INSERT INTO cow (cow_id) VALUES (999999001);
INSERT INTO lactation (cow_id, begin_date, parity) VALUES (999999001, DATE '2020-01-01', 1);
INSERT INTO disease_event (cow_id, event_date) VALUES (999999001, DATE '2020-02-01');
SELECT (SELECT COUNT(*) FROM lactation WHERE cow_id = 999999001) AS lactations_before,
       (SELECT COUNT(*) FROM disease_event WHERE cow_id = 999999001) AS diseases_before FROM dual;
DELETE FROM cow WHERE cow_id = 999999001;
SELECT (SELECT COUNT(*) FROM lactation WHERE cow_id = 999999001) AS lactations_after,
       (SELECT COUNT(*) FROM disease_event WHERE cow_id = 999999001) AS diseases_after FROM dual;
COMMIT;

PROMPT === B. ON DELETE SET NULL: deleting a feed group keeps its rations, group_id becomes NULL ===
INSERT INTO feed_group (group_name) VALUES ('Test group') RETURNING group_id INTO :gid;
INSERT INTO ration (ration_id, group_id, start_date, end_date, protein, nel_mcal, forage, ndf,
                    forage_ndf, adf, fat, uip, nsc, starch, sugar, soluble_fiber)
SELECT 'zz1', :gid, start_date, end_date, protein, nel_mcal, forage, ndf,
       forage_ndf, adf, fat, uip, nsc, starch, sugar, soluble_fiber
FROM ration WHERE ration_id = 'a1';
SELECT ration_id, group_id FROM ration WHERE ration_id = 'zz1';
DELETE FROM feed_group WHERE group_id = :gid;
SELECT ration_id, group_id FROM ration WHERE ration_id = 'zz1';
DELETE FROM ration WHERE ration_id = 'zz1';
COMMIT;

PROMPT === C. NO ACTION: a cow with milk records cannot be deleted (expect ORA-02292, fk_daily_yield_cow) ===
DELETE FROM cow WHERE cow_id = (SELECT MIN(cow_id) FROM daily_yield);

PROMPT === C2. NO ACTION: a THI day with milk records cannot be deleted (expect ORA-02292, fk_daily_yield_thi_daily) ===
DELETE FROM thi_daily WHERE thi_date = DATE '2018-03-15';

SELECT COUNT(*) AS cows_still_there FROM cow;
ROLLBACK;
SPOOL OFF