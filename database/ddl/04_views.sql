-- ============================================================
-- Name    : UMUTONIWASE Nizeyimana Queen
-- Student : 29394
-- Group   : Tuesday (Group B)
-- Project : AirWatch - Air Quality Monitoring and Pollution Alert System
-- Run as  : queen_admin connected to tue_29394_queen_airwatch_db
-- ============================================================
-- Phase IV, Task 6: three views (reporting, summary, protected).

-- 1. Reporting view: joins four tables into one readable result
CREATE OR REPLACE VIEW vw_reading_details AS
SELECT r.reading_id, r.reading_date, s.station_name, c.city_name, c.state_name,
       r.aqi_value, a.category_name
FROM   readings r
JOIN   stations s ON s.station_id = r.station_id
JOIN   cities   c ON c.city_id    = s.city_id
LEFT   JOIN aqi_categories a ON ROUND(r.aqi_value) BETWEEN a.min_aqi AND a.max_aqi;

-- 2. Summary view: monthly average AQI per city (GROUP BY)
CREATE OR REPLACE VIEW vw_city_monthly_summary AS
SELECT c.city_name,
       TRUNC(r.reading_date, 'MM')                         AS month_start,
       COUNT(*)                                            AS reading_count,
       ROUND(AVG(r.aqi_value), 1)                          AS avg_aqi,
       MAX(r.aqi_value)                                    AS max_aqi,
       SUM(CASE WHEN r.aqi_value > 200 THEN 1 ELSE 0 END)  AS unhealthy_days
FROM   readings r
JOIN   stations s ON s.station_id = r.station_id
JOIN   cities   c ON c.city_id    = s.city_id
GROUP  BY c.city_name, TRUNC(r.reading_date, 'MM');

-- 3. Protected view: open alerts, WITH READ ONLY.
-- Alerts must only change through the PL/SQL procedures built in Phase V, so
-- this view (used by dashboards) must not allow INSERT, UPDATE or DELETE.
CREATE OR REPLACE VIEW vw_open_alerts AS
SELECT al.alert_id, al.created_at, al.message, ac.category_name,
       r.reading_date, s.station_name, c.city_name
FROM   alerts al
JOIN   readings r ON r.reading_id = al.reading_id
JOIN   stations s ON s.station_id = r.station_id
JOIN   cities   c ON c.city_id    = s.city_id
LEFT   JOIN aqi_categories ac ON ac.category_id = al.category_id
WHERE  al.status = 'OPEN'
WITH READ ONLY;

-- Query each view and screenshot the results:
-- SELECT * FROM vw_reading_details      FETCH FIRST 10 ROWS ONLY;
-- SELECT * FROM vw_city_monthly_summary FETCH FIRST 10 ROWS ONLY;
-- SELECT * FROM vw_open_alerts          FETCH FIRST 10 ROWS ONLY;
