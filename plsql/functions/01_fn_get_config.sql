-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 01_fn_get_config.sql: lookup of a business threshold from APP_CONFIG
-- ============================================================
CREATE OR REPLACE FUNCTION fn_get_config (p_key IN app_config.config_key%TYPE)
  RETURN app_config.config_value%TYPE
IS
  v_value app_config.config_value%TYPE;
BEGIN
  SELECT config_value INTO v_value FROM app_config WHERE config_key = UPPER(p_key);
  RETURN v_value;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Unknown configuration key: ' || p_key);
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20009, 'fn_get_config failed: ' || SQLERRM);
END fn_get_config;
/
SHOW ERRORS