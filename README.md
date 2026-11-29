# Ride-hailing demand vs weather: New York City

How do recorded Uber and Lyft trips and wait times differ in rain and snow, and what could a ride-hailing company test?

**Tools:** SQL (DuckDB), Python (pandas, matplotlib), Power BI

## Dashboard
![Overview](images/dashboard_overview.png)
![Weather impact](images/dashboard_weather_impact.png)
![When and where](images/dashboard_when_where.png)

## Data
- [NYC TLC High Volume For-Hire Vehicle trip records](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page), October 2025 to September 2026
- [Weather data by Open-Meteo.com](https://open-meteo.com/) (CC BY 4.0): hourly modelled weather near Central Park. I converted times to New York time and aligned rain and snow totals to the start of each hour.
- Data files are not stored in this repository.

## Method
1. Processed 253,409,771 trip records one month at a time to save disk space.
2. Used SQL to summarise them by pickup hour, zone and company.
3. Checked that raw trips = kept + excluded for each month.
4. Joined citywide hourly trips with weather.
5. Compared each hour with the median dry hour for the same month, weekday and clock hour (at least 2 dry hours needed). I left out US federal holidays, 24 and 31 December, 4 July and the repeated clock hour. 8,280 hours were compared.

Rain per hour: light below 2.5 mm, moderate 2.5 to 7.6 mm, heavy above 7.6 mm. Any hour with snowfall counts as snow.

## Cleaning rules
- Excluded 30,100 trips (about 0.012%) with trip time or distance of zero or less, or drop-off not after pickup (except in the repeated clock hour). 253,379,671 trips were kept.
- Negative fares were left out of fare totals, and waits below 0 or above 120 minutes out of wait totals. Those trips were still counted.

## A data issue I found and fixed

While checking my cleaning results, I noticed that November had far more excluded trips than other months (14,288), and 12,309 of them were on 2 November 2025. I found that when clocks went back, some drop-off clock times appeared earlier than pickup times, so my cleaning rule wrongly excluded those trips. I confirmed this by comparing the recorded trip duration with the timestamp difference: 12,203 records matched, within one minute, after adding one hour. I updated the cleaning rule to handle the repeated clock hour separately. After the fix, November exclusions dropped to 2,085, with 20,816,155 trips retained.

## Key findings

1. **Moderate rain:** Median recorded trips were 8.5% higher and median wait times were 4.7% higher than typical dry hours. This comparison covered 92 hours across 44 days.

2. **Snow:** Median recorded trips were 5.2% lower, while median wait times were 12.2% higher than typical dry hours. This comparison covered 168 hours across 30 days.

3. **Time of day:** Moderate or heavy rain mornings showed 16.3% higher median wait times than typical dry hours. However, this finding is based on only 17 hours across 10 days.

4. **Boroughs:** During moderate or heavy rain, Manhattan showed 11.3% higher median trips than typical dry hours, the highest of the five boroughs (Staten Island was lowest at 3.5%). In snow, all five boroughs had lower median trips. The borough-level results can help identify where further investigation may be useful.

## Recommendations to test

1. **Rainy mornings:** Test improving driver availability during moderate or heavy rain mornings. Median wait times were 16.3% higher than typical dry hours (17 hours across 10 days). Measure success by reduced wait times.

2. **Moderate or heavy rain:** Start testing driver availability in Manhattan, where median trips were 11.3% higher than in typical dry hours. Measure success by wait time.

3. **Snow:** Test ways to improve ride availability during snowy conditions. Median wait times were 12.2% higher than typical dry hours. Measure success by reduced wait times.

**Note:** We did not measure driver supply, so these are ideas to test, not proven solutions.

## Limitations
- Only recorded trips are included, so unmet demand is not measured.
- Driver supply was not measured.
- One modelled weather point is used for the whole city.
- Results show associations, not cause. This covers one year.
- Heavy rain has only 9 compared hours, and some time-of-day groups are small.
- Trips are counted by pickup time. In January, 8.69% fell in a different clock hour from their request.
- 85 trips timestamped in the skipped hour on 8 March 2026 have no weather match.

## Project structure
- `notebooks/01-02`: January checks and first summary
- `notebooks/03`: weather data
- `notebooks/04`: monthly processing
- `notebooks/05`: combining and joining
- `notebooks/06`: analysis and Power BI exports
- `notebooks/07`: November investigation and fix
- `sql/`: summary and join queries
- `dashboard/`: Power BI report

## How to reproduce
1. Use Windows with Python 3.12. Install: `python -m pip install duckdb pandas numpy pyarrow requests matplotlib ipykernel` (I used DuckDB 2.0.1).
2. Create the folders `data/raw`, `data/processed` and `images` if missing.
3. Run notebooks 03, 04, 05 and 06 in that order. Notebook 04 downloads about 5.7 GB in total.
4. Notebooks 01 and 02 can be run after 04. Notebook 07 records a one-off investigation.
5. The Power BI report reads CSV files from `data/processed/powerbi`. Update the file paths in Power BI before refreshing.
