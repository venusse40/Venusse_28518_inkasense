-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 01_create_pdb.sql (run as SYSDBA in CDB$ROOT)
-- ============================================================
ALTER SESSION SET CONTAINER = CDB$ROOT;
ALTER SESSION SET db_create_file_dest = 'C:\APP\ORADATA\ORCL';

CREATE PLUGGABLE DATABASE d_28518_venusse_inkasense_db
  ADMIN USER pdbadmin IDENTIFIED BY pdbadmin;

ALTER PLUGGABLE DATABASE d_28518_venusse_inkasense_db OPEN;
ALTER PLUGGABLE DATABASE d_28518_venusse_inkasense_db SAVE STATE;

SHOW PDBS;