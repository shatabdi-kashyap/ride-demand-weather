-- One row per New York hour: trips joined to weather
WITH trips_by_hour AS (
    SELECT
        pickup_hour,
        SUM(trips) AS trips,
        SUM(trips) FILTER (WHERE company_code = 'HV0003') AS uber_trips,
        SUM(trips) FILTER (WHERE company_code = 'HV0005') AS lyft_trips,
        SUM(wait_min_sum) AS wait_min_sum,
        SUM(wait_trips) AS wait_trips,
        SUM(fare_sum) AS fare_sum,
        SUM(fare_trips) AS fare_trips,
        SUM(miles_sum) AS miles_sum,
        SUM(trip_min_sum) AS trip_min_sum
    FROM hourly_zone
    GROUP BY pickup_hour
)
SELECT
    w.weather_hour AS hour_start,
    CAST(COALESCE(t.trips, 0) AS BIGINT) AS trips,
    CAST(COALESCE(t.uber_trips, 0) AS BIGINT) AS uber_trips,
    CAST(COALESCE(t.lyft_trips, 0) AS BIGINT) AS lyft_trips,
    t.wait_min_sum,
    CAST(t.wait_trips AS BIGINT) AS wait_trips,
    t.fare_sum,
    CAST(t.fare_trips AS BIGINT) AS fare_trips,
    t.miles_sum,
    t.trip_min_sum,
    w.weather_hour = TIMESTAMP '2025-11-02 01:00:00' AS is_repeated_hour,
    w.* EXCLUDE (weather_hour)
FROM weather AS w
LEFT JOIN trips_by_hour AS t
    ON t.pickup_hour = w.weather_hour
ORDER BY hour_start
