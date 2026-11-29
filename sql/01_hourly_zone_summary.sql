-- One row per pickup hour, pickup zone and company
SELECT
    date_trunc('hour', pickup_datetime) AS pickup_hour,
    PULocationID AS zone_id,
    hvfhs_license_num AS company_code,
    COUNT(*) AS trips,
    SUM(date_diff('second', request_datetime, pickup_datetime) / 60.0)
        FILTER (WHERE date_diff('second', request_datetime, pickup_datetime) BETWEEN 0 AND 7200) AS wait_min_sum,
    COUNT(*)
        FILTER (WHERE date_diff('second', request_datetime, pickup_datetime) BETWEEN 0 AND 7200) AS wait_trips,
    SUM(base_passenger_fare) FILTER (WHERE base_passenger_fare >= 0) AS fare_sum,
    COUNT(*) FILTER (WHERE base_passenger_fare >= 0) AS fare_trips,
    SUM(trip_miles) AS miles_sum,
    SUM(trip_time) / 60.0 AS trip_min_sum
FROM read_parquet('{input_file}')
WHERE trip_time > 0
  AND trip_miles > 0
    -- Allow for the repeated 1 AM hour when New York clocks went back
  AND (dropoff_datetime > pickup_datetime
       OR (pickup_datetime >= TIMESTAMP '2025-11-02 01:00:00'
           AND pickup_datetime < TIMESTAMP '2025-11-02 02:00:00'))
GROUP BY ALL
ORDER BY pickup_hour, zone_id, company_code
