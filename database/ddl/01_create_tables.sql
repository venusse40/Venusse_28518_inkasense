-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 01_create_tables.sql (run as venusse_admin in the PDB)
-- Parents first, children after.
-- ============================================================
CREATE TABLE cow (
  cow_id      NUMBER(10),
  created_on  DATE DEFAULT SYSDATE
) TABLESPACE inkasense_data;

CREATE TABLE feed_group (
  group_id    NUMBER(5) GENERATED ALWAYS AS IDENTITY,
  group_name  VARCHAR2(60)
) TABLESPACE inkasense_data;

CREATE TABLE thi_daily (
  thi_date    DATE,
  thi_value   NUMBER(9,6)
) TABLESPACE inkasense_data;

CREATE TABLE lactation (
  lactation_id NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  cow_id       NUMBER(10),
  begin_date   DATE,
  parity       NUMBER(2),
  end_date     DATE GENERATED ALWAYS AS (begin_date + 350) VIRTUAL
) TABLESPACE inkasense_data;

CREATE TABLE ration (
  ration_id     VARCHAR2(10),
  group_id      NUMBER(5),
  start_date    DATE,
  end_date      DATE,
  protein       NUMBER(10,6),
  nel_mcal      NUMBER(10,6),
  forage        NUMBER(10,6),
  ndf           NUMBER(10,6),
  forage_ndf    NUMBER(10,6),
  adf           NUMBER(10,6),
  fat           NUMBER(10,6),
  uip           NUMBER(10,6),
  nsc           NUMBER(10,6),
  starch        NUMBER(10,6),
  sugar         NUMBER(10,6),
  soluble_fiber NUMBER(10,6)
) TABLESPACE inkasense_data;

CREATE TABLE daily_yield (
  cow_id      NUMBER(10),
  yield_date  DATE,
  milk_yield  NUMBER(5,1)
) TABLESPACE inkasense_data;

CREATE TABLE disease_event (
  cow_id      NUMBER(10),
  event_date  DATE
) TABLESPACE inkasense_data;

SELECT table_name, tablespace_name FROM user_tables ORDER BY table_name;