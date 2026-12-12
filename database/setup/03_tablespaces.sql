-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Task 3: Create project tablespaces.

ALTER SESSION SET CONTAINER = tue_29394_queen_airwatch_db;

CREATE TABLESPACE airwatch_data
  DATAFILE 'C:\APP\QUEEN\PRODUCT\21C\ORADATA\XE\TUE_29394_QUEEN_AIRWATCH_DB\airwatch_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE airwatch_idx
  DATAFILE 'C:\APP\QUEEN\PRODUCT\21C\ORADATA\XE\TUE_29394_QUEEN_AIRWATCH_DB\airwatch_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE airwatch_temp
  TEMPFILE 'C:\APP\QUEEN\PRODUCT\21C\ORADATA\XE\TUE_29394_QUEEN_AIRWATCH_DB\airwatch_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER queen_admin
  DEFAULT TABLESPACE airwatch_data
  TEMPORARY TABLESPACE airwatch_temp
  QUOTA UNLIMITED ON airwatch_data
  QUOTA UNLIMITED ON airwatch_idx;
  -- Task 3 completed: Project tablespaces and user quotas configured.
