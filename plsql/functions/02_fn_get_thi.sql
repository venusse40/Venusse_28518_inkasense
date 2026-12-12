-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 02_fn_get_thi.sql: lookup of the THI value of one day
-- ============================================================
CREATE OR REPLACE FUNCTION fn_get_thi (p_date IN thi_daily.thi_date%TYPE)
  RETURN thi_daily.thi_value%TYPE
IS
  v_thi thi_daily.thi_value%TYPE;
BEGIN
  IF p_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20010, 'fn_get_thi: a date is required.');
  END IF;
  SELECT thi_value INTO v_thi FROM thi_daily WHERE thi_date = TRUNC(p_date);
  RETURN v_thi;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'No THI value recorded for ' || TO_CHAR(p_date, 'YYYY-MM-DD') || '.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20019, 'fn_get_thi failed: ' || SQLERRM);
END fn_get_thi;
/
SHOW ERRORS