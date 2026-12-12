-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 04_views.sql
-- ============================================================

-- Reporting view: each milk record next to that day's heat-stress index (THI >= 72 = heat stress).
CREATE OR REPLACE VIEW vw_yield_thi_report AS
SELECT y.cow_id, y.yield_date, y.milk_yield, t.thi_value,
       CASE WHEN t.thi_value >= 72 THEN 'HEAT STRESS' ELSE 'COMFORTABLE' END AS heat_status
FROM daily_yield y
JOIN thi_daily t ON t.thi_date = y.yield_date;

-- Summary view (GROUP BY): monthly herd yield and average THI.
CREATE OR REPLACE VIEW vw_monthly_yield_summary AS
SELECT TRUNC(y.yield_date, 'MM') AS month_start,
       COUNT(DISTINCT y.cow_id)  AS cows_milked,
       ROUND(AVG(y.milk_yield), 2) AS avg_yield,
       ROUND(SUM(y.milk_yield), 1) AS total_yield,
       ROUND(AVG(t.thi_value), 2)  AS avg_thi
FROM daily_yield y
JOIN thi_daily t ON t.thi_date = y.yield_date
GROUP BY TRUNC(y.yield_date, 'MM');

-- Reporting view joining three tables: one row per cow with lactation and disease counts.
CREATE OR REPLACE VIEW vw_cow_overview AS
SELECT c.cow_id,
       NVL(l.lactations, 0)     AS lactations,
       NVL(l.max_parity, 0)     AS max_parity,
       NVL(d.disease_events, 0) AS disease_events
FROM cow c
LEFT JOIN (SELECT cow_id, COUNT(*) AS lactations, MAX(parity) AS max_parity
           FROM lactation GROUP BY cow_id) l ON l.cow_id = c.cow_id
LEFT JOIN (SELECT cow_id, COUNT(*) AS disease_events
           FROM disease_event GROUP BY cow_id) d ON d.cow_id = c.cow_id;

-- Protected view: WITH READ ONLY, because ration data is reference data that must be changed
-- only in the base tables, never through a report.
CREATE OR REPLACE VIEW vw_ration_details AS
SELECT r.ration_id, g.group_name, r.start_date, r.end_date, r.protein, r.nel_mcal
FROM ration r
LEFT JOIN feed_group g ON g.group_id = r.group_id
WITH READ ONLY;

SELECT view_name FROM user_views ORDER BY view_name;