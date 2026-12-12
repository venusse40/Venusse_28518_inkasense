-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 10_pkg_yield_alerts.sql
-- Early-warning engine: finds days where a cow's yield fell sharply below her own recent average.
-- Public: generate_alerts, clear_alerts, count_alerts.
-- Private (hidden): classify_severity, batch size, the cursor.
-- ============================================================
CREATE OR REPLACE PACKAGE pkg_yield_alerts AS
  PROCEDURE generate_alerts (p_from IN DATE, p_to IN DATE, p_alerts_created OUT NUMBER);
  PROCEDURE clear_alerts    (p_from IN DATE, p_to IN DATE, p_deleted OUT NUMBER);
  FUNCTION  count_alerts    (p_from IN DATE, p_to IN DATE) RETURN NUMBER;
END pkg_yield_alerts;
/
SHOW ERRORS

CREATE OR REPLACE PACKAGE BODY pkg_yield_alerts AS

  c_batch_size CONSTANT PLS_INTEGER := 1000;   -- private: rows per BULK COLLECT round trip

  ex_bad_range EXCEPTION;
  PRAGMA EXCEPTION_INIT(ex_bad_range, -20201);

  -- Explicit cursor. The window function compares each day with the average of the cow's
  -- previous 7 records (LAG-style baseline). The 14-day look-back gives the first days of the
  -- range a baseline. The window width (7) must be a literal in Oracle.
  CURSOR cur_drops (p_from DATE, p_to DATE, p_threshold NUMBER) IS
    SELECT d.cow_id, d.yield_date, d.milk_yield, d.baseline,
           ROUND((d.baseline - d.milk_yield) / d.baseline * 100, 1) AS drop_pct,
           t.thi_value
    FROM (SELECT y.cow_id, y.yield_date, y.milk_yield,
                 AVG(y.milk_yield) OVER (PARTITION BY y.cow_id ORDER BY y.yield_date
                                         ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING) AS baseline,
                 COUNT(y.milk_yield) OVER (PARTITION BY y.cow_id ORDER BY y.yield_date
                                           ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING) AS n_prev
          FROM daily_yield y
          WHERE y.yield_date BETWEEN p_from - 14 AND p_to) d
    JOIN thi_daily t ON t.thi_date = d.yield_date
    WHERE d.yield_date >= p_from
      AND d.n_prev >= 3
      AND d.baseline > 0
      AND (d.baseline - d.milk_yield) / d.baseline * 100 >= p_threshold;

  TYPE t_drop_tab IS TABLE OF cur_drops%ROWTYPE;
  TYPE t_sev_tab  IS TABLE OF yield_alert.severity%TYPE INDEX BY PLS_INTEGER;

  -- Private helper: urgency class from the size of the drop
  FUNCTION classify_severity (p_drop_pct IN NUMBER, p_critical IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    IF p_drop_pct >= p_critical THEN
      RETURN 'CRITICAL';
    END IF;
    RETURN 'WARNING';
  END classify_severity;

  PROCEDURE clear_alerts (p_from IN DATE, p_to IN DATE, p_deleted OUT NUMBER) IS
  BEGIN
    IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
      RAISE_APPLICATION_ERROR(-20201, 'Start date must be on or before the end date.');
    END IF;
    DELETE FROM yield_alert WHERE alert_date BETWEEN TRUNC(p_from) AND TRUNC(p_to);
    p_deleted := SQL%ROWCOUNT;
  EXCEPTION
    WHEN ex_bad_range THEN
      RAISE;
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20203, 'clear_alerts failed: ' || SQLERRM);
  END clear_alerts;

  PROCEDURE generate_alerts (p_from IN DATE, p_to IN DATE, p_alerts_created OUT NUMBER) IS
    v_threshold NUMBER := fn_get_config('ALERT_DROP_PCT');
    v_critical  NUMBER := fn_get_config('SEVERITY_CRITICAL_PCT');
    v_deleted   NUMBER;
    l_rows      t_drop_tab;
    l_sev       t_sev_tab;
  BEGIN
    IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
      RAISE_APPLICATION_ERROR(-20201, 'Start date must be on or before the end date.');
    END IF;
    p_alerts_created := 0;
    clear_alerts(p_from, p_to, v_deleted);          -- reruns replace old alerts of the range

    OPEN cur_drops(TRUNC(p_from), TRUNC(p_to), v_threshold);
    LOOP
      FETCH cur_drops BULK COLLECT INTO l_rows LIMIT c_batch_size;
      EXIT WHEN l_rows.COUNT = 0;

      l_sev.DELETE;
      FOR i IN 1 .. l_rows.COUNT LOOP
        l_sev(i) := classify_severity(l_rows(i).drop_pct, v_critical);
      END LOOP;

      FORALL i IN 1 .. l_rows.COUNT
        INSERT INTO yield_alert (cow_id, alert_date, milk_yield, baseline_yield,
                                 drop_pct, thi_value, severity)
        VALUES (l_rows(i).cow_id, l_rows(i).yield_date, l_rows(i).milk_yield,
                ROUND(l_rows(i).baseline, 2), l_rows(i).drop_pct, l_rows(i).thi_value, l_sev(i));

      p_alerts_created := p_alerts_created + l_rows.COUNT;
    END LOOP;
    CLOSE cur_drops;
    COMMIT;                                          -- the batch is one complete unit of work
  EXCEPTION
    WHEN ex_bad_range THEN
      RAISE;
    WHEN OTHERS THEN
      IF cur_drops%ISOPEN THEN CLOSE cur_drops; END IF;
      ROLLBACK;
      p_alerts_created := 0;
      RAISE_APPLICATION_ERROR(-20202, 'Alert generation failed and was rolled back: ' || SQLERRM);
  END generate_alerts;

  FUNCTION count_alerts (p_from IN DATE, p_to IN DATE) RETURN NUMBER IS
    v_n NUMBER;
  BEGIN
    IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
      RAISE_APPLICATION_ERROR(-20201, 'Start date must be on or before the end date.');
    END IF;
    SELECT COUNT(*) INTO v_n FROM yield_alert
    WHERE alert_date BETWEEN TRUNC(p_from) AND TRUNC(p_to);
    RETURN v_n;
  EXCEPTION
    WHEN ex_bad_range THEN
      RAISE;
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR(-20204, 'count_alerts failed: ' || SQLERRM);
  END count_alerts;

END pkg_yield_alerts;
/
SHOW ERRORS