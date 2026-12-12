-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 08_prc_record_milk_yield.sql
-- Inserts a daily yield, or corrects it if the cow already has one for that day.
-- p_action returns INSERTED or UPDATED. No COMMIT here: the caller decides.
-- ============================================================
CREATE OR REPLACE PROCEDURE prc_record_milk_yield (
  p_cow_id     IN  cow.cow_id%TYPE,
  p_yield_date IN  daily_yield.yield_date%TYPE,
  p_yield      IN  daily_yield.milk_yield%TYPE,
  p_action     OUT VARCHAR2)
IS
  v_n   PLS_INTEGER;
  v_thi thi_daily.thi_value%TYPE;
BEGIN
  IF fn_is_valid_yield(p_yield) = 'N' THEN
    RAISE_APPLICATION_ERROR(-20121, 'Milk yield ' || NVL(TO_CHAR(p_yield), 'NULL') ||
                            ' kg is outside the allowed range.');
  END IF;
  SELECT COUNT(*) INTO v_n FROM cow WHERE cow_id = p_cow_id;
  IF v_n = 0 THEN
    RAISE_APPLICATION_ERROR(-20123, 'Cow ' || p_cow_id || ' not found.');
  END IF;
  v_thi := fn_get_thi(p_yield_date);   -- raises -20011 when the day has no THI record
  UPDATE daily_yield SET milk_yield = p_yield
  WHERE cow_id = p_cow_id AND yield_date = TRUNC(p_yield_date);
  IF SQL%ROWCOUNT = 0 THEN
    INSERT INTO daily_yield (cow_id, yield_date, milk_yield)
    VALUES (p_cow_id, TRUNC(p_yield_date), p_yield);
    p_action := 'INSERTED';
  ELSE
    p_action := 'UPDATED';
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20129, 'prc_record_milk_yield failed: ' || SQLERRM);
END prc_record_milk_yield;
/
SHOW ERRORS