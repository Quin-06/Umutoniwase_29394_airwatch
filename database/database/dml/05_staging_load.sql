-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 7 (staging) and Phase II quality counts.
-- Staging columns are ALL text, so no row is rejected during the import.
-- Files used: stations.csv and station_day.csv (city_day.csv and the _hour files are not loaded).

DEFINE date_fmt = 'YYYY-MM-DD'
-- After the import, run the "look at the real date text" query below and
-- change date_fmt if the dates are written differently.

CREATE TABLE stg_stations (
  station_id   VARCHAR2(50),
  station_name VARCHAR2(400),
  city         VARCHAR2(100),
  state        VARCHAR2(100),
  status       VARCHAR2(50)
) TABLESPACE airwatch_data;

CREATE TABLE stg_station_day (
  station_id   VARCHAR2(50),
  reading_date VARCHAR2(50),
  pm25         VARCHAR2(50),
  pm10         VARCHAR2(50),
  no_          VARCHAR2(50),
  no2          VARCHAR2(50),
  nox          VARCHAR2(50),
  nh3          VARCHAR2(50),
  co           VARCHAR2(50),
  so2          VARCHAR2(50),
  o3           VARCHAR2(50),
  benzene      VARCHAR2(50),
  toluene      VARCHAR2(50),
  xylene       VARCHAR2(50),
  aqi          VARCHAR2(50),
  aqi_bucket   VARCHAR2(50)
) TABLESPACE airwatch_data;

-- ------------------------------------------------------------
-- IMPORT (SQL Developer): right-click the table > Import Data...
--   1. Choose the CSV file (stations.csv for stg_stations, station_day.csv for stg_station_day).
--   2. Tick "Header" and keep format = csv.
--   3. Import Method: Insert.
--   4. Column mapping: choose "Match By: Position" (the CSV headers differ from the column names).
--   5. Finish. station_day has more than 100,000 rows, so it takes a few minutes.
-- ------------------------------------------------------------

-- Row counts (screenshot): compare with the row counts of the CSV files
SELECT 'stg_stations' AS tbl, COUNT(*) AS row_count FROM stg_stations
UNION ALL
SELECT 'stg_station_day', COUNT(*) FROM stg_station_day;

-- Look at the real date text and set date_fmt above to match it
SELECT reading_date FROM stg_station_day FETCH FIRST 5 ROWS ONLY;

-- ============================================================
-- QUALITY REPORT (Phase II dataset card): counts BEFORE any cleaning
-- ============================================================
-- stations
SELECT COUNT(*)                                               AS stations_rows,
       COUNT(*) - COUNT(status)                               AS status_missing,
       SUM(CASE WHEN station_name <> TRIM(station_name) THEN 1 ELSE 0 END) AS name_has_extra_spaces,
       SUM(CASE WHEN LENGTH(station_name) > 150 THEN 1 ELSE 0 END)         AS name_longer_than_150
FROM   stg_stations;

SELECT status, COUNT(*) AS n FROM stg_stations GROUP BY status ORDER BY status;
SELECT city, COUNT(*) AS stations FROM stg_stations GROUP BY city ORDER BY city;   -- look for spelling variants
SELECT COUNT(*) AS duplicate_station_ids
FROM (SELECT station_id FROM stg_stations GROUP BY station_id HAVING COUNT(*) > 1);

-- station_day: missing values per column
SELECT COUNT(*)                  AS rows_total,
       COUNT(*) - COUNT(pm25)    AS pm25_missing,
       COUNT(*) - COUNT(pm10)    AS pm10_missing,
       COUNT(*) - COUNT(no_)     AS no_missing,
       COUNT(*) - COUNT(no2)     AS no2_missing,
       COUNT(*) - COUNT(nox)     AS nox_missing,
       COUNT(*) - COUNT(nh3)     AS nh3_missing,
       COUNT(*) - COUNT(co)      AS co_missing,
       COUNT(*) - COUNT(so2)     AS so2_missing,
       COUNT(*) - COUNT(o3)      AS o3_missing,
       COUNT(*) - COUNT(benzene) AS benzene_missing,
       COUNT(*) - COUNT(toluene) AS toluene_missing,
       COUNT(*) - COUNT(xylene)  AS xylene_missing,
       COUNT(*) - COUNT(aqi)     AS aqi_missing,
       COUNT(*) - COUNT(aqi_bucket) AS aqi_bucket_missing
FROM   stg_station_day;

-- station_day: duplicates, bad dates, orphan stations, text that is not a number, negatives
SELECT COUNT(*) AS duplicate_station_date_pairs
FROM (SELECT station_id, reading_date FROM stg_station_day
      GROUP BY station_id, reading_date HAVING COUNT(*) > 1);

SELECT COUNT(*) AS invalid_dates
FROM   stg_station_day
WHERE  VALIDATE_CONVERSION(reading_date AS DATE, '&date_fmt') = 0;

SELECT COUNT(*) AS readings_with_unknown_station
FROM   stg_station_day d
WHERE  NOT EXISTS (SELECT 1 FROM stg_stations s WHERE s.station_id = d.station_id);

SELECT COUNT(*) AS aqi_not_a_number
FROM   stg_station_day
WHERE  aqi IS NOT NULL AND VALIDATE_CONVERSION(aqi AS NUMBER) = 0;

SELECT COUNT(*) AS rows_with_negative_value
FROM   stg_station_day
WHERE  (VALIDATE_CONVERSION(pm25 AS NUMBER) = 1 AND TO_NUMBER(pm25) < 0)
   OR  (VALIDATE_CONVERSION(pm10 AS NUMBER) = 1 AND TO_NUMBER(pm10) < 0)
   OR  (VALIDATE_CONVERSION(aqi  AS NUMBER) = 1 AND TO_NUMBER(aqi)  < 0);

SELECT MIN(reading_date) AS first_date_text, MAX(reading_date) AS last_date_text FROM stg_station_day;
