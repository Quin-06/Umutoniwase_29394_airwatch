-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Use a private password when creating this database user.
-- Never store actual passwords in this repository.

ALTER SESSION SET CONTAINER = tue_29394_queen_airwatch_db;
-- Replace the placeholder with your own secure password before execution.

CREATE USER queen_admin IDENTIFIED BY "REPLACE_WITH_YOUR_PASSWORD";
GRANT DBA TO queen_admin;
GRANT CREATE SESSION TO queen_admin;


--   SHOW CON_NAME;
--   SHOW USER;
