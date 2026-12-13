-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Tasks 3 and 4: PK, UNIQUE, CHECK and FOREIGN KEY constraints.
-- All are ENABLED and VALIDATED. PK and UNIQUE indexes go to the index tablespace.

-- Primary keys
ALTER TABLE cities         ADD CONSTRAINT pk_cities         PRIMARY KEY (city_id)      USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE stations       ADD CONSTRAINT pk_stations       PRIMARY KEY (station_id)   USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE pollutants     ADD CONSTRAINT pk_pollutants     PRIMARY KEY (pollutant_id) USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE aqi_categories ADD CONSTRAINT pk_aqi_categories PRIMARY KEY (category_id)  USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE readings       ADD CONSTRAINT pk_readings       PRIMARY KEY (reading_id)   USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE reading_values ADD CONSTRAINT pk_reading_values PRIMARY KEY (reading_id, pollutant_id) USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE alerts         ADD CONSTRAINT pk_alerts         PRIMARY KEY (alert_id)     USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE audit_log      ADD CONSTRAINT pk_audit_log      PRIMARY KEY (audit_id)     USING INDEX TABLESPACE airwatch_idx;

-- Unique constraints
ALTER TABLE cities         ADD CONSTRAINT uq_cities_city_name          UNIQUE (city_name)      USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE stations       ADD CONSTRAINT uq_stations_station_code     UNIQUE (station_code)   USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE pollutants     ADD CONSTRAINT uq_pollutants_pollutant_code UNIQUE (pollutant_code) USING INDEX TABLESPACE airwatch_idx;
ALTER TABLE aqi_categories ADD CONSTRAINT uq_aqi_categories_category_name UNIQUE (category_name) USING INDEX TABLESPACE airwatch_idx;
-- One reading per station per day
ALTER TABLE readings       ADD CONSTRAINT uq_readings_station_date     UNIQUE (station_id, reading_date) USING INDEX TABLESPACE airwatch_idx;

-- Check constraints
ALTER TABLE stations       ADD CONSTRAINT ck_stations_status        CHECK (status IN ('Active','Inactive'));
ALTER TABLE pollutants     ADD CONSTRAINT ck_pollutants_max_valid_value CHECK (max_valid_value > 0);
ALTER TABLE aqi_categories ADD CONSTRAINT ck_aqi_categories_min_aqi CHECK (min_aqi >= 0);
ALTER TABLE aqi_categories ADD CONSTRAINT ck_aqi_categories_max_aqi CHECK (max_aqi >= min_aqi);
ALTER TABLE readings       ADD CONSTRAINT ck_readings_aqi_value     CHECK (aqi_value >= 0);
ALTER TABLE reading_values ADD CONSTRAINT ck_reading_values_concentration CHECK (concentration >= 0);
ALTER TABLE alerts         ADD CONSTRAINT ck_alerts_status          CHECK (status IN ('OPEN','ACKNOWLEDGED','CLOSED'));
ALTER TABLE audit_log      ADD CONSTRAINT ck_audit_log_operation    CHECK (operation IN ('INSERT','UPDATE','DELETE'));

-- Foreign keys and referential actions (Task 4)
-- NO ACTION is Oracle's default, so no ON DELETE clause is written.
ALTER TABLE stations ADD CONSTRAINT fk_stations_cities
  FOREIGN KEY (city_id) REFERENCES cities (city_id);                                   -- NO ACTION
ALTER TABLE readings ADD CONSTRAINT fk_readings_stations
  FOREIGN KEY (station_id) REFERENCES stations (station_id);                           -- NO ACTION
ALTER TABLE reading_values ADD CONSTRAINT fk_reading_values_readings
  FOREIGN KEY (reading_id) REFERENCES readings (reading_id) ON DELETE CASCADE;         -- CASCADE
ALTER TABLE reading_values ADD CONSTRAINT fk_reading_values_pollutants
  FOREIGN KEY (pollutant_id) REFERENCES pollutants (pollutant_id);                     -- NO ACTION
ALTER TABLE alerts ADD CONSTRAINT fk_alerts_readings
  FOREIGN KEY (reading_id) REFERENCES readings (reading_id) ON DELETE CASCADE;         -- CASCADE
ALTER TABLE alerts ADD CONSTRAINT fk_alerts_aqi_categories
  FOREIGN KEY (category_id) REFERENCES aqi_categories (category_id) ON DELETE SET NULL; -- SET NULL

-- Status of every constraint (take a screenshot of this)
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  constraint_name NOT LIKE 'SYS%'
ORDER  BY table_name, constraint_type, constraint_name;
