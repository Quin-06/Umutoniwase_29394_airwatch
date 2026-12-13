-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 3: tables, parent tables first, in the Phase III data tablespace.
-- NOT NULL constraints are named (nn_<table>_<column>) so no SYS_C names appear.

CREATE TABLE cities (
  city_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  city_name  VARCHAR2(60) CONSTRAINT nn_cities_city_name NOT NULL,
  state_name VARCHAR2(60)
) TABLESPACE airwatch_data;

CREATE TABLE stations (
  station_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  station_code VARCHAR2(10)  CONSTRAINT nn_stations_station_code NOT NULL,
  station_name VARCHAR2(150) CONSTRAINT nn_stations_station_name NOT NULL,
  city_id      NUMBER(10)    CONSTRAINT nn_stations_city_id NOT NULL,
  status       VARCHAR2(10)
) TABLESPACE airwatch_data;

CREATE TABLE pollutants (
  pollutant_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  pollutant_code  VARCHAR2(15) CONSTRAINT nn_pollutants_pollutant_code NOT NULL,
  pollutant_name  VARCHAR2(60) CONSTRAINT nn_pollutants_pollutant_name NOT NULL,
  unit_of_measure VARCHAR2(10) DEFAULT 'ug/m3' CONSTRAINT nn_pollutants_unit NOT NULL,
  max_valid_value NUMBER(8,2)
) TABLESPACE airwatch_data;

CREATE TABLE aqi_categories (
  category_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  category_name  VARCHAR2(30) CONSTRAINT nn_aqi_categories_category_name NOT NULL,
  min_aqi        NUMBER(4)    CONSTRAINT nn_aqi_categories_min_aqi NOT NULL,
  max_aqi        NUMBER(4)    CONSTRAINT nn_aqi_categories_max_aqi NOT NULL,
  health_message VARCHAR2(200)
) TABLESPACE airwatch_data;

CREATE TABLE readings (
  reading_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  station_id   NUMBER(10) CONSTRAINT nn_readings_station_id NOT NULL,
  reading_date DATE       CONSTRAINT nn_readings_reading_date NOT NULL,
  aqi_value    NUMBER(5,1)
) TABLESPACE airwatch_data;

-- Junction table: one reading has many pollutants, one pollutant appears in many readings
CREATE TABLE reading_values (
  reading_id    NUMBER(10) CONSTRAINT nn_reading_values_reading_id NOT NULL,
  pollutant_id  NUMBER(10) CONSTRAINT nn_reading_values_pollutant_id NOT NULL,
  concentration NUMBER(8,2) CONSTRAINT nn_reading_values_concentration NOT NULL
) TABLESPACE airwatch_data;

CREATE TABLE alerts (
  alert_id    NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  reading_id  NUMBER(10) CONSTRAINT nn_alerts_reading_id NOT NULL,
  category_id NUMBER(10),
  status      VARCHAR2(15) DEFAULT 'OPEN' CONSTRAINT nn_alerts_status NOT NULL,
  created_at  DATE DEFAULT SYSDATE CONSTRAINT nn_alerts_created_at NOT NULL,
  message     VARCHAR2(200)
) TABLESPACE airwatch_data;

CREATE TABLE audit_log (
  audit_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY,
  table_name VARCHAR2(30) CONSTRAINT nn_audit_log_table_name NOT NULL,
  operation  VARCHAR2(10) CONSTRAINT nn_audit_log_operation NOT NULL,
  changed_by VARCHAR2(30) DEFAULT USER CONSTRAINT nn_audit_log_changed_by NOT NULL,
  changed_at TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_log_changed_at NOT NULL,
  old_value  VARCHAR2(400),
  new_value  VARCHAR2(400)
) TABLESPACE airwatch_data;
