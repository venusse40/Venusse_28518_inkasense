-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 04_fn_is_valid_yield.sql: validation of a daily milk yield (kg) against APP_CONFIG limits
-- ============================================================
CREATE OR REPLACE FUNCTION fn_is_valid_yield (p_yield IN daily_yield.milk_yield%TYPE)
  RETURN VARCHAR2
IS
BEGIN
  IF p_yield IS NULL THEN
    RETURN 'N';
  END IF;
  IF p_yield BETWEEN fn_get_config('YIELD_MIN_KG') AND fn_get_config('YIELD_MAX_KG') THEN
    RETURN 'Y';
  END IF;
  RETURN 'N';
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20029, 'fn_is_valid_yield failed: ' || SQLERRM);
END fn_is_valid_yield;
/
SHOW ERRORS