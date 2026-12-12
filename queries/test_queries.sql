-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: test_queries.sql: joins, GROUP BY, subqueries, views
-- ============================================================
SET LINESIZE 200 PAGESIZE 100
SPOOL screenshots\11_test_queries_output.txt
SELECT sys_context('USERENV','CON_NAME') AS pdb, TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

PROMPT === JOIN: milk yield next to that day's THI ===
SELECT y.cow_id, y.yield_date, y.milk_yield, t.thi_value
FROM daily_yield y JOIN thi_daily t ON t.thi_date = y.yield_date
WHERE y.yield_date = DATE '2018-03-15' AND ROWNUM <= 10;

PROMPT === GROUP BY: average protein per feed group (join ration + feed_group) ===
SELECT g.group_name, COUNT(*) AS rations, ROUND(AVG(r.protein), 2) AS avg_protein
FROM ration r JOIN feed_group g ON g.group_id = r.group_id
GROUP BY g.group_name ORDER BY avg_protein DESC;

PROMPT === GROUP BY: lactations per parity ===
SELECT parity, COUNT(*) AS lactations FROM lactation GROUP BY parity ORDER BY parity;

PROMPT === SUBQUERY: cows whose average yield beats the herd average (top 10) ===
SELECT cow_id, ROUND(AVG(milk_yield), 1) AS avg_yield
FROM daily_yield GROUP BY cow_id
HAVING AVG(milk_yield) > (SELECT AVG(milk_yield) FROM daily_yield)
ORDER BY avg_yield DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === CORRELATED SUBQUERY: disease events that fall outside any lactation of that cow ===
SELECT COUNT(*) AS events_outside_lactation FROM disease_event d
WHERE NOT EXISTS (SELECT 1 FROM lactation l
                  WHERE l.cow_id = d.cow_id AND d.event_date BETWEEN l.begin_date AND l.end_date);

PROMPT === VIEWS ===
SELECT * FROM vw_yield_thi_report WHERE yield_date = DATE '2018-03-15' FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_monthly_yield_summary ORDER BY month_start FETCH FIRST 12 ROWS ONLY;
SELECT * FROM vw_cow_overview ORDER BY disease_events DESC FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_ration_details FETCH FIRST 10 ROWS ONLY;

PROMPT === READ-ONLY VIEW rejects changes (expect ORA-42399) ===
UPDATE vw_ration_details SET protein = 99 WHERE ration_id = 'a1';
SPOOL OFF