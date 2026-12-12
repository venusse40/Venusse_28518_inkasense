-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 03_fn_is_heat_stress.sql: Y if the day's THI is at or above the heat-stress threshold
-- Called from: reports and the alert logic to explain yield drops
-- ============================================================
CREATE OR REPLACE FUNCTION fn_is_heat_stress (p_date IN thi_daily.thi_date%TYPE)
  RETURN VARCHAR2
IS
  v_thi thi_daily.thi_value%TYPE;
BEGIN
  v_thi := fn_get_thi(p_date);
  IF v_thi >= fn_get_config('HEAT_STRESS_THI') THEN
    RETURN 'Y';
  END IF;
  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20012, 'fn_is_heat_stress failed: ' || SQLERRM);
END fn_is_heat_stress;
/
SHOW ERRORS