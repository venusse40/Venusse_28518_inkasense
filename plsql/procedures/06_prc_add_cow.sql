-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 06_prc_add_cow.sql: register a cow. No COMMIT here: the caller decides.
-- ============================================================
CREATE OR REPLACE PROCEDURE prc_add_cow (
  p_cow_id     IN  cow.cow_id%TYPE,
  p_created_on OUT cow.created_on%TYPE)
IS
BEGIN
  IF p_cow_id IS NULL OR p_cow_id <= 0 THEN
    RAISE_APPLICATION_ERROR(-20101, 'Cow id must be a positive number.');
  END IF;
  INSERT INTO cow (cow_id) VALUES (p_cow_id)
  RETURNING created_on INTO p_created_on;
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20102, 'Cow ' || p_cow_id || ' already exists.');
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20109, 'prc_add_cow failed: ' || SQLERRM);
END prc_add_cow;
/
SHOW ERRORS