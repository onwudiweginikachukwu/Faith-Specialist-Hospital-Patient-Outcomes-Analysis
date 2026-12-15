CREATE TABLE admission_details_raw AS SELECT * FROM admission_details;
CREATE TABLE patient_details_raw   AS SELECT * FROM patient_details;
CREATE TABLE doctors_raw           AS SELECT * FROM doctors;
CREATE TABLE risk_factor_raw       AS SELECT * FROM risk_factor;


UPDATE patient_details
SET "Name" = TRIM("Name"),"Sex" = TRIM("Sex"),"Occupation" = TRIM("Occupation"),
   "Level Of Education" = TRIM("Level Of Education"),"Marital Status" = TRIM("Marital Status");


UPDATE doctors
SET "Doctor" = TRIM("Doctor"), "Gender" = TRIM("Gender"), "Email" = TRIM("Email"),
    "Specialization" = TRIM("Specialization");

UPDATE admission_details
SET "DAMA" = TRIM("DAMA") , "Reason For Dama" = TRIM("Reason For Dama"), "Dead" = TRIM("Dead"),
    "Cause Of Death" = TRIM("Cause Of Death"), "CKD" = TRIM("CKD"), "Cause CKD" = TRIM("Cause CKD"),
    "DM" = TRIM("DM"), "Cancer  " = TRIM("Cancer  "), "Type Of Cancer" = TRIM("Type Of Cancer"),
    "PUD" = TRIM("PUD"), "Stroke" = TRIM("Stroke");

UPDATE risk_factor
SET "Alcohol Hx" = TRIM("Alcohol Hx"), "NSAID Use" = TRIM("NSAID Use"), "Tobacco Hx" = TRIM("Tobacco Hx");

UPDATE patient_details SET "Occupation" = REPLACE("Occupation", '  ', ' ');
UPDATE patient_details SET "Name"  = REPLACE("Name", '  ', ' ');

UPDATE admission_details SET "Reason For Dama" = NULL WHERE "Reason For Dama" = '';
UPDATE admission_details SET "Cause Of Death"  = NULL WHERE "Cause Of Death" = '';
UPDATE admission_details SET "Cause CKD"       = NULL WHERE "Cause CKD" = '';
UPDATE admission_details SET "Type Of Cancer"  = NULL WHERE "Type Of Cancer" = '';

UPDATE patient_details
SET "Level Of Education" = 'Not Recorded'
WHERE "Level Of Education" IS NULL OR "Level Of Education" = '';


UPDATE admission_details
SET "Cause Of Death" = CASE
    WHEN LOWER("Cause Of Death") = 'pulmonary emolism'         THEN 'Pulmonary Embolism'
    WHEN LOWER("Cause Of Death") = 'rvd related complications' THEN 'Rvd'
    ELSE "Cause Of Death"
END;

UPDATE patient_details
SET "Occupation" = CASE
    WHEN LOWER("Occupation") = 'auxillary nurse'      THEN 'Nurse'
    WHEN LOWER("Occupation") = 'nursing'              THEN 'Nurse'
    WHEN LOWER("Occupation") = 'muscician'            THEN 'Musician'
    WHEN LOWER("Occupation") = 'medical practioner'   THEN 'Medical Practitioner'
    WHEN LOWER("Occupation") = 'petent medicine vendor' THEN 'Patent Medicine Vendor'
    WHEN LOWER("Occupation") LIKE 'mid%wifery'        THEN 'Midwife'
    WHEN LOWER("Occupation") = 'brick layer'          THEN 'Bricklayer'
    WHEN LOWER("Occupation") = 'gold smith'           THEN 'Goldsmith'
    WHEN LOWER("Occupation") = 'police man'           THEN 'Police Officer'
    WHEN LOWER("Occupation") = 'sales girl'           THEN 'Sales Person'
    WHEN LOWER("Occupation") = 'automobile mechanic'  THEN 'Mechanic'
    WHEN LOWER("Occupation") = 'public servant'       THEN 'Civil Servant'
    WHEN LOWER("Occupation") = 'stylist'              THEN 'Hair Stylist'
    WHEN LOWER("Occupation") = 'seamstress'           THEN 'Tailor'
    WHEN LOWER("Occupation") = 'tailoring'            THEN 'Tailor'
    WHEN LOWER("Occupation") = 'sailor'               THEN 'Seaman'
    WHEN LOWER("Occupation") = 'teaching'             THEN 'Teacher'
    WHEN LOWER("Occupation") = 'farming'              THEN 'Farmer'
    WHEN LOWER("Occupation") = 'fishing'              THEN 'Fisherman'
    WHEN LOWER("Occupation") = 'plumbing'             THEN 'Plumber'
    WHEN LOWER("Occupation") = 'trading'              THEN 'Trader'
    WHEN LOWER("Occupation") = 'engineering'          THEN 'Engineer'
    WHEN LOWER("Occupation") = 'fashion designing'    THEN 'Fashion Designer'
    ELSE "Occupation"
END;

SELECT DISTINCT "Cause Of Death" FROM admission_details ORDER BY 1;
SELECT DISTINCT "Cause CKD"   FROM admission_details ORDER BY 1;
SELECT DISTINCT "Type Of Cancer" FROM admission_details ORDER BY 1;
SELECT DISTINCT "Occupation"     FROM patient_details   ORDER BY 1;


SELECT "Doctor", "Gender", "Email", "Specialization",
       COUNT(*) AS times_entered, MIN("Doctor_id") AS first_id, MAX("Doctor_id") AS second_id
FROM doctors
GROUP BY "Doctor", "Gender", "Email", "Specialization"
HAVING COUNT(*) > 1;


SELECT COUNT(*) AS admissions_for_d052 FROM admission_details WHERE "Doctor Id" = 'D052';

DELETE FROM doctors WHERE "Doctor_id" = 'D052';

SELECT MIN("Age") AS youngest, MAX("Age") AS oldest FROM patient_details;

ALTER TABLE patient_details ADD COLUMN "Age Group" VARCHAR(20);

UPDATE patient_details
SET "Age Group" = CASE
    WHEN "Age" IS NULL THEN 'Not Recorded'
    WHEN "Age" <= 17   THEN '0 to 17'
    WHEN "Age" <= 35   THEN '18 to 35'
    WHEN "Age" <= 50   THEN '36 to 50'
    WHEN "Age" <= 65   THEN '51 to 65'
    ELSE 'Above 65'
END;

SELECT * FROM  patient_details 

SELECT
    COUNT(*) AS total_admissions,
    COUNT(DISTINCT "Pt id") AS total_patients,
    ROUND(100.0 * SUM(CASE WHEN "DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
    ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details;

### OBJECTIVE 1: DEMOGRAPHICS VS OUTCOMES

SELECT p."Age Group",
       COUNT(*) AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details a
JOIN patient_details p ON a."Pt id" = p."Pt id"
GROUP BY p."Age Group"
ORDER BY MIN(p."Age");


SELECT p."Sex",
       COUNT(*) AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details a
JOIN patient_details p ON a."Pt id"= p."Pt id"
GROUP BY p."Sex";


SELECT p."Occupation",
       COUNT(*) AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details a
JOIN patient_details p ON a."Pt id" = p."Pt id"
GROUP BY p."Occupation"
HAVING COUNT(*) >= 20
ORDER BY mortality_rate DESC;

### OBJECTIVE 2: REASONS FOR DAMA

SELECT "Reason For Dama", COUNT(*) AS dama_cases
FROM admission_details
WHERE "DAMA"= 'Yes'
GROUP BY "Reason For Dama"
ORDER BY dama_cases DESC;


SELECT d."Specialization",
       COUNT(*) AS admissions,
       SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) AS dama_cases,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate
FROM admission_details a
JOIN doctors d ON  a."Doctor Id"  = d."Doctor_id"
GROUP BY d."Specialization"
ORDER BY dama_rate DESC;


### OBJECTIVE 3: CHRONIC ILLNESS\

### Cases and mortality rate for each condition 

SELECT 'CKD' AS condition_name, COUNT(*) AS cases,
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details WHERE "CKD" = 'Yes'
UNION ALL
SELECT 'Diabetes', COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details WHERE "DM" = 'Yes'
UNION ALL
SELECT 'Cancer', COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details WHERE "Cancer  " = 'Yes'
UNION ALL
SELECT 'PUD', COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details WHERE "PUD" = 'Yes'
UNION ALL
SELECT 'Stroke', COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN "Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details WHERE "Stroke" = 'Yes';


 ### Share of admissions with at least one of the five conditions (each patient counted once) 
 
SELECT COUNT(*) AS admissions,
       SUM(CASE WHEN "CKD" = 'Yes' OR "DM" = 'Yes' OR "Cancer  " = 'Yes' OR "PUD" = 'Yes' OR "Stroke" = 'Yes'
                THEN 1 ELSE 0 END) AS chronic_cases,
       ROUND(100.0 * SUM(CASE WHEN "CKD" = 'Yes' OR "DM" = 'Yes' OR "Cancer  " = 'Yes' OR "PUD" = 'Yes' OR "Stroke" = 'Yes'
                THEN 1 ELSE 0 END) / COUNT(*), 1) AS chronic_prevalence
FROM admission_details;


### Causes of CKD and types of cancer 

SELECT "Cause CKD", COUNT(*) AS cases
FROM admission_details WHERE "CKD" = 'Yes'
GROUP BY "Cause CKD" ORDER BY cases DESC;

SELECT "Type Of Cancer" , COUNT(*) AS cases
FROM admission_details WHERE "Cancer  " = 'Yes'
GROUP BY "Type Of Cancer" ORDER BY cases DESC;


### Causes of death 

SELECT "Cause Of Death" , COUNT(*) AS deaths
FROM admission_details WHERE "Dead" = 'Yes'
GROUP BY "Cause Of Death" ORDER BY deaths DESC;


### OBJECTIVE 4: LIFESTYLE FACTORS

SELECT 'Alcohol' AS factor, r."Alcohol Hx" AS history, COUNT(*) AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate
FROM admission_details a JOIN risk_factor r ON a."Pt id" = r."Pt id"
GROUP BY r."Alcohol Hx"
UNION ALL
SELECT 'Tobacco', r."Tobacco Hx", COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1),
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details a JOIN risk_factor r ON a."Pt id" = r."Pt id" 
GROUP BY r."Tobacco Hx"
UNION ALL
SELECT 'NSAID', r."NSAID Use", COUNT(*),
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1),
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
FROM admission_details a JOIN risk_factor r ON a."Pt id" = r."Pt id"
GROUP BY "NSAID Use" ;


### OBJECTIVE 5: DOCTOR PERFORMANCE

### By specialization 

SELECT d."Specialization",
       COUNT(*) AS admissions,
       COUNT(DISTINCT d."Doctor_id") AS doctors_with_admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1) AS mortality_rate
FROM admission_details a
JOIN doctors d ON a."Doctor Id" = d."Doctor_id"
GROUP BY d."Specialization"
ORDER BY admissions DESC;


 ### By doctor (LEFT JOIN keeps doctors with zero admissions) 
 
SELECT d."Specialization", d."Doctor",
       COUNT( a."Pt id") AS admissions,
       ROUND(100.0 * SUM(CASE WHEN a."DAMA" = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(a."Pt id"), 0), 1) AS dama_rate,
       ROUND(100.0 * SUM(CASE WHEN a."Dead" = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT( a."Pt id" ), 0), 1) AS mortality_rate
FROM doctors d
LEFT JOIN admission_details a ON a."Doctor Id" = d."Doctor_id"
GROUP BY d."Specialization", d."Doctor"
ORDER BY d."Specialization", admissions DESC;