-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 03_tablespaces.sql
-- ============================================================
ALTER SESSION SET CONTAINER = d_28518_venusse_inkasense_db;
ALTER SESSION SET db_create_file_dest = 'C:\APP\ORADATA\ORCL';

CREATE TABLESPACE inkasense_data DATAFILE SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE inkasense_idx DATAFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE inkasense_temp TEMPFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER venusse_admin
  DEFAULT TABLESPACE inkasense_data
  TEMPORARY TABLESPACE inkasense_temp
  QUOTA UNLIMITED ON inkasense_data
  QUOTA UNLIMITED ON inkasense_idx;