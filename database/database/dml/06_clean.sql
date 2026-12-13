-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 8: clean the staging tables. Each step prints how many rows it changed.
-- Run in SQL Developer as a script (F5) with DBMS_OUTPUT on (View > Dbms Output), and screenshot the output.
-- The raw CSV files are never touched; only the staging copies are cleaned.
SET SERVEROUTPUT ON SIZE UNLIMITED

DEFINE date_fmt = 'YYYY-MM-DD'

DECLARE
  PROCEDURE run_step (p_label IN VARCHAR2, p_sql IN VARCHAR2) IS
  BEGIN
    EXECUTE IMMEDIATE p_sql;
    DBMS_OUTPUT.PUT_LINE(RPAD(p_label, 62) || ' rows changed: ' || SQL%ROWCOUNT);
  END run_step;
BEGIN
  -- 1. Trim leading and trailing spaces in every text column
  FOR t IN (SELECT 'STG_STATIONS' AS tbl FROM dual UNION ALL SELECT 'STG_STATION_DAY' FROM dual) LOOP
    FOR c IN (SELECT column_name FROM user_tab_columns WHERE table_name = t.tbl) LOOP
      run_step('Trim ' || t.tbl || '.' || c.column_name,
               'UPDATE ' || t.tbl || ' SET ' || c.column_name || ' = TRIM(' || c.column_name ||
               ') WHERE ' || c.column_name || ' <> TRIM(' || c.column_name || ')');
    END LOOP;
  END LOOP;

  -- 2. Standardise spelling and case of city, state and status (merges variants such as "delhi" / "DELHI")
  run_step('Standardise case of city',   'UPDATE stg_stations SET city   = INITCAP(city)   WHERE city   <> INITCAP(city)');
  run_step('Standardise case of state',  'UPDATE stg_stations SET state  = INITCAP(state)  WHERE state  <> INITCAP(state)');
  run_step('Standardise case of status', 'UPDATE stg_stations SET status = INITCAP(status) WHERE status <> INITCAP(status)');

  -- 3. Convert text that is not a valid number to NULL (concentrations and AQI)
  FOR c IN (SELECT column_name FROM user_tab_columns
            WHERE  table_name = 'STG_STATION_DAY'
            AND    column_name NOT IN ('STATION_ID', 'READING_DATE', 'AQI_BUCKET')) LOOP
    run_step('Non-numeric text to NULL in ' || c.column_name,
             'UPDATE stg_station_day SET ' || c.column_name || ' = NULL WHERE ' || c.column_name ||
             ' IS NOT NULL AND VALIDATE_CONVERSION(' || c.column_name || ' AS NUMBER) = 0');
  END LOOP;

  -- 4. Negative concentrations or AQI are impossible: set to NULL
  FOR c IN (SELECT column_name FROM user_tab_columns
            WHERE  table_name = 'STG_STATION_DAY'
            AND    column_name NOT IN ('STATION_ID', 'READING_DATE', 'AQI_BUCKET')) LOOP
    run_step('Negative values to NULL in ' || c.column_name,
             'UPDATE stg_station_day SET ' || c.column_name || ' = NULL WHERE ' || c.column_name ||
             ' IS NOT NULL AND TO_NUMBER(' || c.column_name || ') < 0');
  END LOOP;

  -- 5. Remove duplicates (keep one row per station and per station/date)
  run_step('Remove duplicate stations',
           'DELETE FROM stg_stations WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_stations GROUP BY station_id)');
  run_step('Remove duplicate station/date rows',
           'DELETE FROM stg_station_day WHERE ROWID NOT IN (SELECT MIN(ROWID) FROM stg_station_day GROUP BY station_id, reading_date)');

  -- 6. Remove rows that can never be loaded
  run_step('Remove rows with an invalid date',
           'DELETE FROM stg_station_day WHERE VALIDATE_CONVERSION(reading_date AS DATE, ''&date_fmt'') = 0');
  run_step('Remove readings of unknown stations',
           'DELETE FROM stg_station_day d WHERE NOT EXISTS (SELECT 1 FROM stg_stations s WHERE s.station_id = d.station_id)');
  run_step('Remove stations with no city',
           'DELETE FROM stg_stations WHERE city IS NULL');
END;
/
COMMIT;

SELECT 'stg_stations' AS tbl, COUNT(*) AS rows_after_cleaning FROM stg_stations
UNION ALL
SELECT 'stg_station_day', COUNT(*) FROM stg_station_day;
