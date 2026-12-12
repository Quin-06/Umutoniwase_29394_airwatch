-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Task 2: Create the PDB admin user (lab convention: password = first name)
-- Replace 'queen' (user and password) if your first name is different.

ALTER SESSION SET CONTAINER = tue_29394_queen_airwatch_db;
-- Replace the placeholder with your own secure password before execution.

CREATE USER queen_admin IDENTIFIED BY "REPLACE_WITH_YOUR_PASSWORD";
GRANT DBA TO queen_admin;
GRANT CREATE SESSION TO queen_admin;

-- Confirm the connection (screenshot this):
--   CONNECT queen_admin/queen@localhost:1521/tue_29394_queen_airwatch_db
--   SHOW CON_NAME;
--   SHOW USER;
