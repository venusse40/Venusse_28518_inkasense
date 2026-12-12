-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 05_staging_load.sql
-- Staging tables: every column is text, so no row is rejected during the load.
-- Load with SQL*Loader (control files in database/dml/loader/) from the repo folder.
-- ============================================================
CREATE TABLE stg_lactation (uid_txt VARCHAR2(100), begin_txt VARCHAR2(100),
                            end_txt VARCHAR2(100), parity_txt VARCHAR2(100)) TABLESPACE inkasense_data;

CREATE TABLE stg_thi (time_txt VARCHAR2(100), thi_txt VARCHAR2(100)) TABLESPACE inkasense_data;

CREATE TABLE stg_disease (uid_txt VARCHAR2(100), day_txt VARCHAR2(100),
                          begin_txt VARCHAR2(100), end_txt VARCHAR2(100)) TABLESPACE inkasense_data;

CREATE TABLE stg_formula (
  ration_id_txt VARCHAR2(100), group_txt VARCHAR2(100), start_txt VARCHAR2(100),
  end_txt VARCHAR2(100), protein_txt VARCHAR2(100), nel_txt VARCHAR2(100),
  forage_txt VARCHAR2(100), ndf_txt VARCHAR2(100), forage_ndf_txt VARCHAR2(100),
  adf_txt VARCHAR2(100), fat_txt VARCHAR2(100), uip_txt VARCHAR2(100),
  nsc_txt VARCHAR2(100), starch_txt VARCHAR2(100), sugar_txt VARCHAR2(100),
  soluble_fiber_txt VARCHAR2(100)) TABLESPACE inkasense_data;

CREATE TABLE stg_yield (uid_txt VARCHAR2(100), time_txt VARCHAR2(100),
                        yield_txt VARCHAR2(100)) TABLESPACE inkasense_data;

-- Expected after loading: 36616, 1858, 32044, 162, 911704
-- SELECT 'stg_lactation' t, COUNT(*) n FROM stg_lactation UNION ALL
-- SELECT 'stg_thi', COUNT(*) FROM stg_thi UNION ALL
-- SELECT 'stg_disease', COUNT(*) FROM stg_disease UNION ALL
-- SELECT 'stg_formula', COUNT(*) FROM stg_formula UNION ALL
-- SELECT 'stg_yield', COUNT(*) FROM stg_yield;