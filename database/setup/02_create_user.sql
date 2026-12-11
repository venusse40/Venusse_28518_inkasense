-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 02_create_user.sql
-- ============================================================
ALTER SESSION SET CONTAINER = d_28518_venusse_inkasense_db;

-- Lab-only convention: password = first name. Never do this on a real system.
CREATE USER venusse_admin IDENTIFIED BY venusse;
GRANT DBA TO venusse_admin;

SELECT username FROM dba_users WHERE username = 'VENUSSE_ADMIN';