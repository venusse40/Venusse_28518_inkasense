-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 05_fn_cow_avg_yield.sql: average milk yield of one cow over a date range
-- ============================================================
CREATE OR REPLACE FUNCTION fn_cow_avg_yield (
  p_cow_id IN cow.cow_id%TYPE,
  p_from   IN DATE,
  p_to     IN DATE)
  RETURN NUMBER
IS
  v_n   PLS_INTEGER;
  v_avg NUMBER;
BEGIN
  IF p_from IS NULL OR p_to IS NULL OR p_from > p_to THEN
    RAISE_APPLICATION_ERROR(-20031, 'Start date must be on or before the end date.');
  END IF;
  SELECT COUNT(*) INTO v_n FROM cow WHERE cow_id = p_cow_id;
  IF v_n = 0 THEN
    RAISE_APPLICATION_ERROR(-20032, 'Cow ' || p_cow_id || ' not found.');
  END IF;
  SELECT ROUND(AVG(milk_yield), 2) INTO v_avg
  FROM daily_yield
  WHERE cow_id = p_cow_id AND yield_date BETWEEN TRUNC(p_from) AND TRUNC(p_to);
  RETURN v_avg;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20039, 'fn_cow_avg_yield failed: ' || SQLERRM);
END fn_cow_avg_yield;
/
SHOW ERRORS