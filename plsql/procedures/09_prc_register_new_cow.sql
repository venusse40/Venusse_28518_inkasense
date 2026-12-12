-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 09_prc_register_new_cow.sql
-- One business transaction: cow + first lactation + first yield succeed or fail together.
-- A SAVEPOINT is set first; on any error ROLLBACK TO the savepoint undoes all three inserts.
-- COMMIT happens here, because this procedure is the complete unit of work.
-- ============================================================
CREATE OR REPLACE PROCEDURE prc_register_new_cow (
  p_cow_id     IN cow.cow_id%TYPE,
  p_begin_date IN lactation.begin_date%TYPE,
  p_yield_date IN daily_yield.yield_date%TYPE,
  p_yield      IN daily_yield.milk_yield%TYPE)
IS
  v_created cow.created_on%TYPE;
  v_parity  lactation.parity%TYPE;
  v_action  VARCHAR2(10);
BEGIN
  SAVEPOINT sp_register_cow;
  prc_add_cow(p_cow_id, v_created);
  prc_start_lactation(p_cow_id, p_begin_date, v_parity);
  prc_record_milk_yield(p_cow_id, p_yield_date, p_yield, v_action);
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_register_cow;
    IF SQLCODE BETWEEN -20999 AND -20000 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20199, 'Registration failed and was rolled back: ' || SQLERRM);
END prc_register_new_cow;
/
SHOW ERRORS