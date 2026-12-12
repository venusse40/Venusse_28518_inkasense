-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 07_prc_start_lactation.sql
-- Starts a lactation. p_parity is IN OUT: pass NULL and the procedure assigns the next parity.
-- A new lactation may not begin inside an existing one (end date counts as inside).
-- No COMMIT here: the caller decides.
-- ============================================================
CREATE OR REPLACE PROCEDURE prc_start_lactation (
  p_cow_id     IN     cow.cow_id%TYPE,
  p_begin_date IN     lactation.begin_date%TYPE,
  p_parity     IN OUT lactation.parity%TYPE)
IS
  v_n PLS_INTEGER;
  ex_check_violated EXCEPTION;
  PRAGMA EXCEPTION_INIT(ex_check_violated, -2290);
BEGIN
  IF p_begin_date IS NULL THEN
    RAISE_APPLICATION_ERROR(-20115, 'A begin date is required.');
  END IF;
  SELECT COUNT(*) INTO v_n FROM cow WHERE cow_id = p_cow_id;
  IF v_n = 0 THEN
    RAISE_APPLICATION_ERROR(-20111, 'Cow ' || p_cow_id || ' not found.');
  END IF;
  SELECT COUNT(*) INTO v_n FROM lactation
  WHERE cow_id = p_cow_id AND TRUNC(p_begin_date) BETWEEN begin_date AND end_date;
  IF v_n > 0 THEN
    RAISE_APPLICATION_ERROR(-20114, 'Cow ' || p_cow_id || ' is already in a lactation on ' ||
                            TO_CHAR(p_begin_date, 'YYYY-MM-DD') || '.');
  END IF;
  IF p_parity IS NULL THEN
    SELECT NVL(MAX(parity), 0) + 1 INTO p_parity FROM lactation WHERE cow_id = p_cow_id;
  END IF;
  INSERT INTO lactation (cow_id, begin_date, parity)
  VALUES (p_cow_id, TRUNC(p_begin_date), p_parity);
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20112, 'This lactation already exists for cow ' || p_cow_id || '.');
  WHEN ex_check_violated THEN
    RAISE_APPLICATION_ERROR(-20113, 'Invalid parity (allowed 1 to 20) or begin date.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20119, 'prc_start_lactation failed: ' || SQLERRM);
END prc_start_lactation;
/
SHOW ERRORS