-- ============================================================
-- Name: Venusse | Student ID: 28518 | Group: D | Project: INKA SENSE
-- Script: 04_archive_log.sql (SYSDBA, CDB root, LOCAL installation only)
-- ============================================================
-- Archive logging is a CDB-level setting, not a PDB setting.
-- All PDBs in a CDB share one set of redo logs and one control file.
-- Archiving copies those shared redo logs, so it cannot be switched on for one PDB.
-- Changing the mode needs the whole CDB mounted, which means a full CDB restart.
ALTER SESSION SET CONTAINER = CDB$ROOT;

-- Current mode (before):
SELECT log_mode FROM v$database;

SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE ALL OPEN;

-- Mode (after):
SELECT log_mode FROM v$database;
ARCHIVE LOG LIST