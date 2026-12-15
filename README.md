# Faith-Specialist-Hospital-Patient-Outcomes-Analysis
**SQL (PostgreSQL, DBeaver) and Power BI project on discharge against medical advice, chronic disease and mortality**
By Onwudiwe Ginikachukwu, Healthcare Data Analyst

![Dashboard Overview](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Dashboard%20.png)

## Project Overview

Faith Specialist Hospital has collected years of patient data, but management could not use it to understand three growing concerns: patients being discharged against medical advice (DAMA), a rising trend in chronic disease, and a concerning mortality rate among certain patient groups.

I acted as the hospital's data analyst. I cleaned and analysed 1,478 admissions in SQL, built a data model and an interactive dashboard in Power BI, and wrote a management report with findings and recommendations.

**Headline results:** 18.7% of admissions ended in DAMA and 19.6% ended in death. Cost was the main recorded reason patients left, General Surgery and Anesthesiology lost the most patients, and Emergency Medicine carried the heaviest workload with the highest mortality rate.

## Business Objectives

1. Analyse patient demographics in relation to hospital outcomes.
2. Identify common reasons for discharge against medical advice.
3. Examine the prevalence and impact of chronic illnesses among patients.
4. Assess the impact of lifestyle factors on hospital outcomes.
5. Evaluate the performance of doctors based on specialization and workload.
6. Provide data driven insights in written format and build a Power BI dashboard.

## Tools Used

* **PostgreSQL** and **DBeaver** for data cleaning, validation and analysis
* **Power Query** for data checks and transformation in Power BI
* **Power BI** and **DAX** for the data model, measures and dashboard
* **Microsoft Word / Google Docs** for the written report

## Dataset

The data has four tables:

* **admission_details:** one row per admission, with outcome fields (DAMA, reason for DAMA, dead, cause of death), chronic condition fields (CKD, cause of CKD, diabetes, cancer, type of cancer, PUD, stroke) and the doctor linked to the admission
* **patient_details:** patient ID, name, age, sex, occupation, level of education and marital status
* **doctors:** doctor ID, name, gender, email and specialization
* **risk_factor:** alcohol, tobacco and NSAID history for each patient

There are 1,478 admissions handled by doctors across seven specializations: Emergency Medicine, Nephrology, Cardiology, General Surgery, Dermatology, Anesthesiology and Orthopedics. The admission data has no date columns, so trends over time could not be analysed.

## Project Workflow

1. Import the raw data into PostgreSQL
2. Back up the raw tables
3. Clean and standardise the data in SQL
4. Build the table relationships (primary and foreign keys)
5. Validate the cleaned data
6. Answer each business objective with SQL queries
7. Rebuild the model and measures in Power BI and design the dashboard
8. Write the management story and recommendations

## Part 1: SQL

The full script is in [faith_hospital_analysis.sql](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Faith_hospital_analysis.sql).

### 1. Backup

Raw copies of all four tables were created first, so every cleaning step could be checked against the original data.

```sql
CREATE TABLE admission_details_raw AS SELECT * FROM admission_details;
CREATE TABLE patient_details_raw   AS SELECT * FROM patient_details;
CREATE TABLE doctors_raw           AS SELECT * FROM doctors;
CREATE TABLE risk_factor_raw       AS SELECT * FROM risk_factor;
```

### 2. Data cleaning

* **Trimmed text** in every text column and removed double spaces, so identical values are not treated as different categories
* **Converted empty text to NULL** so blanks are never counted as a cause of death, CKD or cancer type
* **Merged labels that mean the same thing**, for example Mechanic and Automobile Mechanic, Public Servant and Civil Servant.
* Standardized texts


### 3. Duplicate check

A unique ID does not prove a unique person, so duplicates in the doctors table were checked by comparing name, gender, email and specialization together. One doctor appeared twice under two IDs. The row with no admissions linked to it (D052) was removed and D021 was kept.

```sql
SELECT "Doctor", "Gender", "Email", "Specialization",
       COUNT(*) AS times_entered,
       MIN("Doctor_id") AS first_id,
       MAX("Doctor_id") AS second_id
FROM doctors
GROUP BY "Doctor", "Gender", "Email", "Specialization"
HAVING COUNT(*) > 1;

DELETE FROM doctors WHERE "Doctor_id" = 'D052';
```

Doctors with no admissions were kept, because zero workload is itself a finding.

### 4. Relationships

Primary keys were set on doctors and patient_details, and foreign keys on admission_details and risk_factor. Orphan checks were run first, so every admission links to a valid doctor and patient.

 ![ DBeaver ER diagram](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Relationship%20.png)

### 5. Age groups

A new age_group column was created, because the data has 76 different ages, which cannot be read on a chart.

```sql
ALTER TABLE patient_details ADD COLUMN "Age Group" VARCHAR(20);

UPDATE patient_details
SET "Age Group" = CASE
    WHEN "Age" IS NULL THEN 'Not Recorded'
    WHEN "Age" <= 17 THEN '0 to 17'
    WHEN "Age" <= 35 THEN '18 to 35'
    WHEN "Age" <= 50 THEN '36 to 50'
    WHEN "Age" <= 65 THEN '51 to 65'
    ELSE 'Above 65'
END;
```

### 6. Validation

After cleaning, the headline numbers were calculated in SQL and matched against the Power BI results.

```sql
SELECT COUNT(*) AS total_admissions,
       ROUND(100.0 * SUM(CASE WHEN "DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details;
```

Result: **1,478 admissions, 18.7% DAMA rate, 19.6% mortality rate.**


### 7. Analysis queries

One set of queries answers each objective.

* **Objective 1:** admissions, DAMA rate and mortality rate by age group, sex and occupation (occupations with at least 20 admissions)
* **Objective 2:** count of DAMA cases by reason, and DAMA rate by specialization
* **Objective 3:** cases and mortality rate for CKD, diabetes, cancer, PUD and stroke, the share of admissions with at least one condition, causes of CKD, types of cancer and causes of death
* **Objective 4:** mortality rate and DAMA rate by alcohol, tobacco and NSAID history
* **Objective 5:** admissions, DAMA rate and mortality rate by specialization and by doctor, using a LEFT JOIN so doctors with zero admissions still appear

```sql
SELECT d."Specialization",
       COUNT(*) AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details a
JOIN doctors d ON a."Doctor Id" = d."Doctor_id"
GROUP BY d."Specialization"
ORDER BY admissions DESC;
```

## Part 2: Power BI

### Data model

The four tables were connected on Doctor_id (doctors to admission details) and Pt id (patient details and risk factor to admission details).

### Measures

All rates were built as DAX measures, so they recalculate correctly for whatever group is on a chart.

```
Total Admissions = COUNTROWS('admission details')
DAMA Cases = CALCULATE([Total Admissions], 'admission details'[DAMA] = "Yes")
DAMA Rate = DIVIDE([DAMA Cases], [Total Admissions], 0)
Deaths = CALCULATE([Total Admissions], 'admission details'[Dead] = "Yes")
Mortality Rate = DIVIDE([Deaths], [Total Admissions], 0)
```

Cases and mortality rate measures were also created for each chronic condition, together with Chronic Disease Prevalence (patients with at least one of the five conditions, counted once) and Admissions per Doctor.

### Dashboard

The dashboard has five cards (Total Admissions, DAMA Rate, Mortality Rate, Chronic Disease Prevalence, Total Patients), four charts, and slicers for Specialization, Age Group and Sex.

![Full dashboard](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Dashboard%20.png)


### Management story page

A dedicated page tells management what we know, what we don't know, what we cannot conclude, and what to do next.

![Management story page](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Fsms.png)

## Key Findings

* **DAMA:** 18.7% of admissions ended in DAMA. Financial constraint is the leading recorded reason, far ahead of no improvement and the doctors' strike.
* **Where patients leave:** General Surgery (26.7%) and Anesthesiology (28.4%) have the highest DAMA rates, well above the hospital average. Patients aged 18 to 35 have the highest DAMA rate, at about 24%.
* **Mortality:** 19.6% of admissions ended in death. Mortality is highest among patients above 65, closely followed by those aged 51 to 65.
* **Chronic disease:** Stroke and CKD are the most common conditions among admitted patients. Cancer has the highest mortality rate, at about 57%, but it affects far fewer patients, so it should be read with care.
* **Lifestyle:** Tobacco, alcohol and NSAID history did not show a higher mortality rate. Alcohol history is linked to a higher DAMA rate, about 26% against about 17% for patients without it.
* **Doctors:** Emergency Medicine carries the heaviest workload (384 of 1,478 admissions) and the highest specialty mortality rate (31.5%). Workload is uneven across doctors, and doctor level rates must be read with admission counts and case severity in mind.

## Recommendations

1. Offer payment plans and financial counselling, starting with General Surgery and Anesthesiology patients.
2. Run structured discharge counselling for patients aged 18 to 35 and for patients with an alcohol history.
3. Strengthen screening and follow up for stroke and CKD, and review the care pathway for cancer patients.
4. Review staffing and triage in Emergency Medicine.
5. Balance workload across doctors within each specialization.
6. Record dates, severity on arrival, the reason for every DAMA case and one consistent label for each diagnosis from now on.

## Limitations

* There are no dates in the data, so reported increases in DAMA and chronic disease could not be verified.
* Many groups are small, especially individual doctors, some occupations and cancer, so their rates are unstable.
* Severity on arrival was not recorded, so rates across doctors and specializations are not adjusted for how sick patients were.
* Level of education is mostly missing.
* The findings describe admitted patients and are associations, not causes.

## Repository Structure

```
faith-specialist-hospital-analysis/
    README.md
    faith_hospital_analysis.sql
    faith_hospital_dashboard.pbix
    images/
```

## How to Reproduce

1. Create a PostgreSQL database and import the four tables.
2. Run [faith_hospital_analysis.sql](https://github.com/onwudiweginikachukwu/Faith-Specialist-Hospital-Patient-Outcomes-Analysis/blob/main/Faith_hospital_analysis.sql) one section at a time, starting with the backup.
3. Check that the validation query returns 1,478 admissions, an 18.7% DAMA rate and a 19.6% mortality rate.
4. Open the Power BI file and refresh the data source.

## About the Analyst

Onwudiwe Ginikachukwu, Healthcare Data Analyst

[LinkedIn link](https://www.linkedin.com/in/onwudiwe-ginikachukwu)

[Email address](onwudiweginikachukwu2020@gmail.com)

This project was completed as part of the Ziontech Hub data analytics programme.
