-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Task 1: Create the pluggable database. Run as SYSDBA in the CDB root.
-- NOTE: check your datafile path first:
--   SELECT name FROM v$datafile WHERE con_id = 2;   -- the PDB$SEED files
-- then edit the two paths in FILE_NAME_CONVERT below to match your system.

-- Replace the placeholder with a secure password before execution.
CREATE PLUGGABLE DATABASE tue_29394_queen_airwatch_db
  ADMIN USER pdb_setup IDENTIFIED BY "REPLACE_WITH_YOUR_PASSWORD"
FILE_NAME_CONVERT = (
  'C:\APP\QUEEN\PRODUCT\21C\ORADATA\XE\PDBSEED\',
  'C:\APP\QUEEN\PRODUCT\21C\ORADATA\XE\TUE_29394_QUEEN_AIRWATCH_DB\'
);

ALTER PLUGGABLE DATABASE tue_29394_queen_airwatch_db OPEN;

-- Save state so the PDB opens automatically after a restart
ALTER PLUGGABLE DATABASE tue_29394_queen_airwatch_db SAVE STATE;

SHOW PDBS;
