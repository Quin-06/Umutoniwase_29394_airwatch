-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 5: indexes, all stored in the index tablespace.
-- PK and UNIQUE constraints already created indexes in 02_constraints.sql.
-- fk_readings_stations is covered by uq_readings_station_date (station_id is its
-- leading column) and fk_reading_values_readings by pk_reading_values.

-- Foreign key columns not already covered
CREATE INDEX idx_stations_city_id          ON stations (city_id)               TABLESPACE airwatch_idx;
CREATE INDEX idx_reading_values_pollutant_id ON reading_values (pollutant_id)  TABLESPACE airwatch_idx;
CREATE INDEX idx_alerts_reading_id         ON alerts (reading_id)              TABLESPACE airwatch_idx;
CREATE INDEX idx_alerts_category_id        ON alerts (category_id)             TABLESPACE airwatch_idx;

-- Columns used often in WHERE / ORDER BY / date-range queries
CREATE INDEX idx_readings_reading_date     ON readings (reading_date)          TABLESPACE airwatch_idx;

-- Composite index: open alerts, newest first
CREATE INDEX idx_alerts_status_created_at  ON alerts (status, created_at)      TABLESPACE airwatch_idx;

-- Function-based index: case-insensitive station name search
CREATE INDEX idx_stations_upper_station_name ON stations (UPPER(station_name)) TABLESPACE airwatch_idx;

-- Execution plan before and after (for one query, run before and after creating
-- idx_readings_reading_date, and screenshot both):
-- EXPLAIN PLAN FOR SELECT * FROM readings WHERE reading_date = DATE '2019-06-01';
-- SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
