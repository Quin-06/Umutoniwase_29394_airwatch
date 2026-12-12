
-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- ============================================================
-- Task 4: Enable archive logging at the CDB level.
-- Archive logging is configured at the CDB level because
-- all PDBs share the same database instance and redo logs.
-- Individual PDBs cannot independently enable ARCHIVELOG mode.
-- This setting applies to the local Oracle installation.

SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ARCHIVE LOG LIST;


