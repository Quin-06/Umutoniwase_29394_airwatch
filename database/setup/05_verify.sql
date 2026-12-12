
-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Task 5: Verify database configuration.

-- Verify PDB status
SHOW PDBS;

-- Switch to AirWatch
ALTER SESSION SET CONTAINER = TUE_29394_QUEEN_AIRWATCH_DB;

-- Verify administrator and tablespaces
SELECT USERNAME, ACCOUNT_STATUS,
       DEFAULT_TABLESPACE, TEMPORARY_TABLESPACE
FROM DBA_USERS
WHERE USERNAME = 'QUEEN_ADMIN';

-- Verify tablespace sizes and autoextension
SELECT TABLESPACE_NAME, BYTES/1024/1024 AS SIZE_MB,
       AUTOEXTENSIBLE, MAXBYTES/1024/1024 AS MAX_SIZE_MB
FROM DBA_DATA_FILES
WHERE TABLESPACE_NAME IN ('AIRWATCH_DATA', 'AIRWATCH_IDX');

SELECT TABLESPACE_NAME, BYTES/1024/1024 AS SIZE_MB,
       AUTOEXTENSIBLE, MAXBYTES/1024/1024 AS MAX_SIZE_MB
FROM DBA_TEMP_FILES
WHERE TABLESPACE_NAME = 'AIRWATCH_TEMP';

-- Verify unlimited quotas
SELECT TABLESPACE_NAME, MAX_BYTES
FROM DBA_TS_QUOTAS
WHERE USERNAME = 'QUEEN_ADMIN';

-- Verify archive logging at CDB level
ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;

