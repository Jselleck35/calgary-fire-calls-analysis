# Calgary Fire Emergency Response Calls Analysis (2016–2025)

A self-directed statistical analysis of Calgary Fire Department emergency response calls, using City of Calgary open data and IBM SPSS Statistics.

**Interactive dashboard:** [Calgary Fire Calls and Station Coverage on Tableau Public](https://public.tableau.com/app/profile/justin.selleck/viz/CalgaryFireCallsandStationCoverage/Dashboard1)

## Questions

1. How has call volume changed over time, and is the growth broad-based or driven by a few incident types?
2. Are there reliable weekday and seasonal patterns?
3. Which days had unusually high volume, and what was happening on those days?
4. How much of the daily variation can trend, month and weekday explain?

## Data

- **Source:** City of Calgary Open Data Portal, *Fire Emergency Response Calls*
- **Period:** 2016 to 2025. The source data starts partway through 2015 and runs into late 2026, so I kept complete years only.
- **Unit of analysis:** daily call counts by incident type, aggregated from the source records

**Validation:** my 2019 total (62,904 calls) matches the figure in the Calgary Fire Department's annual report.

## Methods (SPSS)

| Step | Procedure |
|---|---|
| Prepare | Converted dates, then used Aggregate to build a new dataset of daily counts by incident type |
| Growth by incident type | Weight Cases, Crosstabs with chi-square and Cramér's V |
| Weekday differences | One-way ANOVA with Tukey post hoc tests |
| Unusual days | Explore (outliers), and each day's volume relative to its year's average |
| Explaining daily volume | GLM / regression with a linear trend, month and weekday |

## Key findings

- **Growth:** calls rose about **47% from 2019 to 2025**, with a dip in 2024.
- **Broad-based:** Cramér's V = **0.041**, a very weak association between year and incident type. Most types grew at similar rates rather than one type driving the increase. Fire calls grew most (+93%), while Hazardous Condition calls fell slightly (−4%).
- **Weekdays:** Sundays were about **9% quieter than Fridays**.
- **Highest-volume days** (relative to that year's average) lined up with severe weather events:

  | Date | Volume vs. year average | Event |
  |---|---|---|
  | June 13, 2020 | 222% | Hailstorm |
  | July 2, 2021 | 204% | Storm |
  | June 14, 2022 | 194% | Flood risk |
  | January 15, 2024 | 184% | Cold snap |
  | January 1, 2018 | 180% | New Year's Day |

- **Regression:** trend + month + weekday explains about **60% of daily variation (R² = 0.595)**, with a trend of roughly **+11.7 calls per day per year**. Modelling year as a factor instead of a linear trend raises R² to 0.686.

## Lessons learned and limitations

- **Aggregate into a new dataset.** Adding aggregated variables to the active dataset duplicated rows and inflated N about sevenfold. After fixing it, the daily dataset had one row per day: 3,653 days, or 522 per weekday.
- **Missing zero days.** The source has no rows for days with zero calls of a given type, so averages for rare types are inflated unless zeros are filled in. For example, Severe Weather averages about 0.23 calls per day, not 2.04.
- **Collinearity.** Year as a factor and a linear trend can't go in the same model, so I ran them as two separate models.
- Call counts reflect demand for service, not incident severity or response performance.

## Files

| File | Description |
|---|---|
| `data/Fire_Emergency_Response_Calls.csv` | Source data from the City of Calgary Open Data Portal |
| `syntax/fire_calls_analysis.sps` | SPSS syntax for data preparation and every analysis |
| `output/fire_calls_output.pdf` | Exported SPSS output |
| `tableau/` | Tableau-ready data: daily calls by incident type (zero days filled), community coverage GeoJSON, fire station locations |
| `README.md` | This summary |

To reproduce the results, update the file paths at the top and bottom of the syntax file to match your folder, then run the whole file in SPSS.

The data is published by the City of Calgary under the Open Government Licence – City of Calgary.

## Next steps

- Reproduce the analysis in R (tidyverse)
- Map call rates per 1,000 residents by community in QGIS
- Build a forecast of daily call volume in Python

## Tools

IBM SPSS Statistics, Tableau Public, City of Calgary Open Data
