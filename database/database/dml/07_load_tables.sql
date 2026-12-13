-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 9: move the cleaned data into the real tables, parent tables first.
-- Needs: 00_seed_lookups.sql (pollutants, AQI categories) and 06_clean.sql already run.
-- To keep the tables a manageable size, only one year of readings is loaded.
-- Change load_from / load_to to load more.
-- Do this BEFORE creating the Phase VI weekday triggers, which would block the inserts.

DEFINE date_fmt  = 'YYYY-MM-DD'
DEFINE load_from = '2019-01-01'
DEFINE load_to   = '2019-12-31'

-- 1. Parents: cities
INSERT INTO cities (city_name, state_name)
SELECT city, MIN(state)
FROM   stg_stations
WHERE  city IS NOT NULL
GROUP  BY city;

-- 2. Stations (child of cities). Status outside Active/Inactive becomes NULL; long names are cut to 150.
INSERT INTO stations (station_code, station_name, city_id, status)
SELECT s.station_id,
       SUBSTR(s.station_name, 1, 150),
       c.city_id,
       CASE WHEN s.status IN ('Active', 'Inactive') THEN s.status ELSE NULL END
FROM   stg_stations s
JOIN   cities c ON c.city_name = s.city;

-- 3. Readings (child of stations)
INSERT INTO readings (station_id, reading_date, aqi_value)
SELECT st.station_id,
       TO_DATE(d.reading_date, '&date_fmt'),
       TO_NUMBER(d.aqi)
FROM   stg_station_day d
JOIN   stations st ON st.station_code = d.station_id
WHERE  TO_DATE(d.reading_date, '&date_fmt')
       BETWEEN TO_DATE('&load_from', 'YYYY-MM-DD') AND TO_DATE('&load_to', 'YYYY-MM-DD');

-- 4. Pollutant values (junction table): one row per reading and pollutant, empty values skipped
INSERT INTO reading_values (reading_id, pollutant_id, concentration)
SELECT r.reading_id, p.pollutant_id, TO_NUMBER(u.val)
FROM  (SELECT station_id, reading_date, pollutant_code, val
       FROM   stg_station_day
       UNPIVOT EXCLUDE NULLS (val FOR pollutant_code IN
         (pm25    AS 'PM2.5', pm10    AS 'PM10',  no_      AS 'NO',      no2     AS 'NO2',
          nox     AS 'NOX',   nh3     AS 'NH3',   co       AS 'CO',      so2     AS 'SO2',
          o3      AS 'O3',    benzene AS 'BENZENE', toluene AS 'TOLUENE', xylene AS 'XYLENE'))) u
JOIN   stations   st ON st.station_code  = u.station_id
JOIN   readings   r  ON r.station_id     = st.station_id
                    AND r.reading_date   = TO_DATE(u.reading_date, '&date_fmt')
JOIN   pollutants p  ON p.pollutant_code = u.pollutant_code
WHERE  TO_DATE(u.reading_date, '&date_fmt')
       BETWEEN TO_DATE('&load_from', 'YYYY-MM-DD') AND TO_DATE('&load_to', 'YYYY-MM-DD');

COMMIT;

-- Row counts (screenshot)
SELECT 'CITIES' AS tbl, COUNT(*) AS row_count FROM cities
UNION ALL SELECT 'STATIONS',       COUNT(*) FROM stations
UNION ALL SELECT 'POLLUTANTS',     COUNT(*) FROM pollutants
UNION ALL SELECT 'AQI_CATEGORIES', COUNT(*) FROM aqi_categories
UNION ALL SELECT 'READINGS',       COUNT(*) FROM readings
UNION ALL SELECT 'READING_VALUES', COUNT(*) FROM reading_values;
