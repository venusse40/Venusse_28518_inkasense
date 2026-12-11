-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 05_verify.sql (run from the repo folder so the spool path works)
-- ============================================================
SET LINESIZE 200 PAGESIZE 100
COLUMN name FORMAT A32
COLUMN username FORMAT A15
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
COLUMN tablespace_name FORMAT A18
SPOOL screenshots\05_verify_output.txt

ALTER SESSION SET CONTAINER = CDB$ROOT;
SELECT TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time FROM dual;

-- 1. PDB exists and is open
SELECT name, open_mode FROM v$pdbs;

-- 4. Archive log mode
SELECT log_mode FROM v$database;

ALTER SESSION SET CONTAINER = d_28518_venusse_inkasense_db;
SELECT sys_context('USERENV', 'CON_NAME') AS pdb FROM dual;

-- 2. Admin user tablespaces
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'VENUSSE_ADMIN';

-- 3. Tablespaces: size, autoextend, max size
SELECT tablespace_name, ROUND(bytes/1024/1024) AS size_mb,
       autoextensible, ROUND(maxbytes/1024/1024) AS max_mb
FROM dba_data_files WHERE tablespace_name LIKE 'INKASENSE%'
UNION ALL
SELECT tablespace_name, ROUND(bytes/1024/1024), autoextensible, ROUND(maxbytes/1024/1024)
FROM dba_temp_files WHERE tablespace_name LIKE 'INKASENSE%';

SPOOL OFF