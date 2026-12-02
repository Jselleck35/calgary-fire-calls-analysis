* Encoding: UTF-8.
* =====================================================================.
* Calgary Fire Emergency Response Calls Analysis.
* Author: Justin Selleck.
* Data: City of Calgary Open Data, Fire Emergency Response Calls.
* Tool: IBM SPSS Statistics.
* =====================================================================.

* ---------------------------------------------------------------------.
* 1. Import the data.
*    Update the file path below to where the CSV is saved.
* ---------------------------------------------------------------------.
GET DATA
  /TYPE=TXT
  /FILE='C:\Users\jsell\Documents\GitHub\calgary-fire-calls-analysis\data\Fire_Emergency_Response_Calls.csv'
  /ENCODING='UTF8'
  /DELIMITERS=","
  /QUALIFIER='"'
  /ARRANGEMENT=DELIMITED
  /FIRSTCASE=2
  /VARIABLES=
   date A10
   AlarmYear F4
   AlarmMonth F2
   AlarmDay F2
   MajorIncidentType A25
   IncidentCount F3
   id A35.
CACHE.
EXECUTE.
DATASET NAME Seasonality WINDOW=FRONT.

* Keep complete years only (2015 and 2026 are partial years).
SELECT IF (AlarmYear >= 2016 AND AlarmYear <= 2025).
EXECUTE.

* Build a numeric date from the year, month and day columns.
COMPUTE date_num = DATE.DMY(AlarmDay, AlarmMonth, AlarmYear).
FORMATS date_num (EDATE10).
EXECUTE.

* ---------------------------------------------------------------------.
* 2. Daily totals in a NEW dataset (one row per day).
*    Adding them to the active dataset duplicates rows and inflates N.
* ---------------------------------------------------------------------.
DATASET DECLARE Daily.
AGGREGATE
  /OUTFILE='Daily'
  /BREAK=date_num AlarmYear AlarmMonth
  /Daily_Calls=SUM(IncidentCount).
DATASET ACTIVATE Daily.

COMPUTE Weekday = XDATE.WKDAY(date_num).
VALUE LABELS Weekday 1 'Sunday' 2 'Monday' 3 'Tuesday' 4 'Wednesday'
  5 'Thursday' 6 'Friday' 7 'Saturday'.

* Linear trend in years.
COMPUTE Years_Since_2016 = (date_num - DATE.DMY(1,1,2016)) / (365.25 * 86400).

* Each day's volume relative to its year's average.
AGGREGATE
  /OUTFILE=* MODE=ADDVARIABLES
  /BREAK=AlarmYear
  /Year_Avg=MEAN(Daily_Calls).
COMPUTE Pct_of_Year_Avg = Daily_Calls / Year_Avg * 100.
EXECUTE.

* ---------------------------------------------------------------------.
* 3. Yearly totals (validation: 2019 should match the annual report).
* ---------------------------------------------------------------------.
MEANS TABLES=Daily_Calls BY AlarmYear
  /CELLS=SUM MEAN COUNT.

* ---------------------------------------------------------------------.
* 4. Weekday differences: one-way ANOVA with Tukey.
* ---------------------------------------------------------------------.
ONEWAY Daily_Calls BY Weekday
  /ES=OVERALL
  /STATISTICS DESCRIPTIVES
  /MISSING ANALYSIS
  /CRITERIA=CILEVEL(0.95)
  /POSTHOC=TUKEY ALPHA(0.05).

* ---------------------------------------------------------------------.
* 5. Unusual days: outliers in volume relative to the year average.
* ---------------------------------------------------------------------.
EXAMINE VARIABLES=Pct_of_Year_Avg
  /ID=date_num
  /PLOT BOXPLOT STEMLEAF HISTOGRAM
  /COMPARE GROUPS
  /STATISTICS DESCRIPTIVES EXTREME
  /CINTERVAL 95
  /MISSING LISTWISE
  /NOTOTAL.

* ---------------------------------------------------------------------.
* 6. Regression models for daily volume.
*    Model A: linear trend + month + weekday.
*    Model B: year as a factor + month + weekday.
*    Year factor and trend are run separately to avoid collinearity.
* ---------------------------------------------------------------------.
UNIANOVA Daily_Calls BY AlarmMonth Weekday WITH Years_Since_2016
  /METHOD=SSTYPE(3)
  /INTERCEPT=INCLUDE
  /SAVE=PRED
  /PRINT ETASQ PARAMETER
  /CRITERIA=ALPHA(.05)
  /DESIGN=AlarmMonth Years_Since_2016 Weekday.

UNIANOVA Daily_Calls BY AlarmYear AlarmMonth Weekday
  /METHOD=SSTYPE(3)
  /INTERCEPT=INCLUDE
  /PRINT ETASQ
  /CRITERIA=ALPHA(.05)
  /DESIGN=AlarmYear AlarmMonth Weekday.

* ---------------------------------------------------------------------.
* 7. Incident type by year: crosstabs with chi-square and Cramer's V.
*    Uses the original dataset weighted by call counts.
* ---------------------------------------------------------------------.
DATASET ACTIVATE Seasonality.
WEIGHT BY IncidentCount.

CROSSTABS
  /TABLES=MajorIncidentType BY AlarmYear
  /FORMAT=AVALUE TABLES
  /STATISTICS=CHISQ PHI
  /CELLS=COUNT COLUMN
  /COUNT ROUND CELL.

WEIGHT OFF.

* Average calls per day by incident type.
* Note: days with zero calls of a type are not in the data, so means
* for rare types are overstated.
MEANS TABLES=IncidentCount BY MajorIncidentType
  /CELLS=MEAN COUNT SUM.

* ---------------------------------------------------------------------.
* 8. Export the output to PDF.
* ---------------------------------------------------------------------.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE
  /PDF DOCUMENTFILE='C:\Users\jsell\Documents\GitHub\calgary-fire-calls-analysis\output\fire_calls_output.pdf'.
