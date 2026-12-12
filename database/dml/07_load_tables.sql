-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 07_load_tables.sql
-- Parents first (COW, FEED_GROUP, THI_DAILY), then children.
-- ============================================================
SET TIMING ON LINESIZE 200
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- Parent tables
INSERT INTO cow (cow_id)
SELECT TO_NUMBER(uid_txt) FROM stg_lactation
UNION
SELECT TO_NUMBER(uid_txt) FROM stg_disease
UNION
SELECT TO_NUMBER(uid_txt) FROM stg_yield;

INSERT INTO feed_group (group_name)
SELECT DISTINCT group_txt FROM stg_formula ORDER BY group_txt;

INSERT INTO thi_daily (thi_date, thi_value)
SELECT TO_DATE(time_txt, 'YYYY-MM-DD'), TO_NUMBER(thi_txt) FROM stg_thi;
COMMIT;

-- Child tables
INSERT INTO lactation (cow_id, begin_date, parity)
SELECT TO_NUMBER(uid_txt), TO_DATE(begin_txt, 'YYYY-MM-DD'), TO_NUMBER(parity_txt)
FROM stg_lactation;

INSERT INTO ration (ration_id, group_id, start_date, end_date, protein, nel_mcal, forage, ndf,
                    forage_ndf, adf, fat, uip, nsc, starch, sugar, soluble_fiber)
SELECT f.ration_id_txt, g.group_id,
       TO_DATE(f.start_txt, 'YYYY-MM-DD'), TO_DATE(f.end_txt, 'YYYY-MM-DD'),
       TO_NUMBER(f.protein_txt), TO_NUMBER(f.nel_txt), TO_NUMBER(f.forage_txt),
       TO_NUMBER(f.ndf_txt), TO_NUMBER(f.forage_ndf_txt), TO_NUMBER(f.adf_txt),
       TO_NUMBER(f.fat_txt), TO_NUMBER(f.uip_txt), TO_NUMBER(f.nsc_txt),
       TO_NUMBER(f.starch_txt), TO_NUMBER(f.sugar_txt), TO_NUMBER(f.soluble_fiber_txt)
FROM stg_formula f
JOIN feed_group g ON g.group_name = f.group_txt;

INSERT INTO disease_event (cow_id, event_date)
SELECT TO_NUMBER(uid_txt), TO_DATE(day_txt, 'YYYY-MM-DD') FROM stg_disease;
COMMIT;

INSERT /*+ APPEND */ INTO daily_yield (cow_id, yield_date, milk_yield)
SELECT TO_NUMBER(uid_txt), TO_DATE(time_txt, 'YYYY-MM-DD'), TO_NUMBER(yield_txt)
FROM stg_yield;
COMMIT;

-- Row counts: staging vs tables
SELECT 'cow' AS tbl, COUNT(*) AS n FROM cow UNION ALL
SELECT 'feed_group', COUNT(*) FROM feed_group UNION ALL
SELECT 'thi_daily', COUNT(*) FROM thi_daily UNION ALL
SELECT 'lactation', COUNT(*) FROM lactation UNION ALL
SELECT 'ration', COUNT(*) FROM ration UNION ALL
SELECT 'disease_event', COUNT(*) FROM disease_event UNION ALL
SELECT 'daily_yield', COUNT(*) FROM daily_yield;

SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_time FROM dual;