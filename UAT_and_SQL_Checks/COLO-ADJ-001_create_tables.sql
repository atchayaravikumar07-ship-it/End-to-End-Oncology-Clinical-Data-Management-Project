-- =====================================================================
-- COLO-ADJ-001 : PostgreSQL table build script (simulated study)
-- One table per eCRF form (F01 to F12). Built from the CRF design workbook.
--
-- DESIGN NOTES
--   * Tables are staging tables: no NOT NULL, key or CHECK constraints, so data
--     with planted errors still loads and can be found by the SQL checks.
--   * row_id is added automatically and is not in the CSV files.
--   * date = YYYY-MM-DD, numeric = numbers, boolean = true/false or yes/no,
--     text = everything else. Values of the wrong type will fail to import.
--   * Column names are the CRF working variable names in lower case.
--   * Multi-select values (F11 rcsite) are stored as one text value, with the
--     choices separated by a semicolon.
-- =====================================================================
--
-- 

-- F01_Demographics
CREATE TABLE IF NOT EXISTS f01_demographics (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  rficdtc    date,  -- Informed consent date
  brthdtc    date,  -- Date of birth
  sex        text,  -- Sex
  race       text,  -- Race
  height     numeric  -- Height
);

-- F02_Inclusion_Exclusion
CREATE TABLE IF NOT EXISTS f02_inclusion_exclusion (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  iedtc      date,  -- Eligibility Assessment Date
  ieinc01    text,  -- Age 18 or older at informed consent
  ieinc02    text,  -- Stage II colon adenocarcinoma (histology confirmed)
  ieinc03    text,  -- Tumor completely removed by surgery
  ieinc04    text,  -- ECOG 0 or 1
  ieinc05    text,  -- Randomization within 8 weeks after surgery
  ieinc06    text,  -- Written informed consent
  ieexc01    text,  -- Stage I, III or IV disease
  ieexc02    text,  -- Rectal cancer
  ieexc03    text,  -- Previous chemo or radiotherapy for this cancer
  ieexc04    text,  -- Another active cancer
  ieexc05    text  -- Pregnant or breastfeeding
);

-- F03_Baseline_Cancer
CREATE TABLE IF NOT EXISTS f03_baseline_cancer (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  mhcell     text,  -- Histology Type
  mhdtc      date,  -- Date of Original Diagnosis
  mhloc      text,  -- Tumor Anatomical Location
  mhstage    text,  -- Stage II Substage
  mht4fl     text,  -- T4 Tumor Status
  mhgradfl   text,  -- Poorly Differentiated Histology
  mhvnsvfl   text,  -- Vascular Invasion Present?
  mhlympfl   text,  -- Lymphatic Invasion Present?
  mhprnfl    text,  -- Perineural Invasion Present?
  mhobstfl   text,  -- Bowel Obstruction at Initial Presentation
  mhperffl   text,  -- Tumor Perforation at Initial Presentation
  mhmsr      text  -- MMR/MSI Biomarker Status
);

-- F04_Surgery_Pathology
CREATE TABLE IF NOT EXISTS f04_surgery_pathology (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  prdtc      date,  -- Date of Surgery
  prtrt      text,  -- Surgical Procedure Type
  prappr     text,  -- Operative Approach
  prmarg     text,  -- Resection Margin Status
  prlnum     numeric,  -- Total Lymph Nodes Examined
  prlnpos    numeric,  -- Number of Positive Lymph Nodes
  prpathdtc  date  -- Pathology Report Date
);

-- F05_Randomization
CREATE TABLE IF NOT EXISTS f05_randomization (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  randdtc    date,  -- Randomization Date
  randstrat  text,  -- Assigned Stratification Factor (Stratum)
  arm        text,  -- Assigned Treatment Arm
  randelig   text  -- Eligibility Confirmed
);

-- F06_Vital_Signs_ECOG
CREATE TABLE IF NOT EXISTS f06_vital_signs_ecog (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  visit      text,  -- Visit Name
  vsdtc      date,  -- Visit Date
  vsstat     boolean,  -- All Vital Signs Not Done
  sysbp      numeric,  -- Systolic Blood Pressure
  diabp      numeric,  -- Diastolic Blood Pressure
  hr         numeric,  -- Heart Rate
  temp       numeric,  -- Body Temperature
  weight     numeric,  -- Weight (per visit)
  ecog       text  -- ECOG Performance Status
);

-- F07_Safety_Labs_CEA
CREATE TABLE IF NOT EXISTS f07_safety_labs_cea (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  visit      text,  -- Visit Name
  lbdtc      date,  -- Collection Date
  lbtest     text,  -- Laboratory Test
  lbstat     boolean,  -- Test Not Done
  lborres    numeric,  -- Result
  lborresu   text,  -- Unit
  lbnrlo     numeric,  -- Normal Range Low
  lbnrhi     numeric  -- Normal Range High
);

-- F08_Study_Drug_Exposure
CREATE TABLE IF NOT EXISTS f08_study_drug_exposure (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  excycle    numeric,  -- Treatment Cycle Number
  exstdtc    date,  -- Cycle Start Date
  expldose   numeric,  -- Planned Dose per Administration
  exdose     numeric,  -- Actual Dose per Administration
  exdays     numeric,  -- Total Days Taken in Cycle
  exmod      text,  -- Dose Modification Status
  exredose   numeric,  -- Reduced Dose Amount
  exdelay    numeric,  -- Duration of Delay
  exreas     text  -- Primary Reason for Modification
);

-- F09_Adverse_Events
CREATE TABLE IF NOT EXISTS f09_adverse_events (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  aeterm     text,  -- Adverse Event Term
  aestdtc    date,  -- AE Start Date
  aeendtc    date,  -- AE End Date
  aeongo     boolean,  -- Ongoing
  aetoxgr    text,  -- CTCAE Grade
  aeser      text,  -- Serious
  aesdth     boolean,  -- Seriousness: Death
  aeshosp    boolean,  -- Seriousness: Hospitalization
  aeslife    boolean,  -- Seriousness: Life-threatening
  aesdisab   boolean,  -- Seriousness: Disability
  aescong    boolean,  -- Seriousness: Congenital anomaly
  aesmie     boolean,  -- Seriousness: Other medically important
  aerel      text,  -- Relationship to Study Drug
  aeacn      text,  -- Action Taken
  aeout      text  -- Outcome
);

-- F10_Concomitant_Medications
CREATE TABLE IF NOT EXISTS f10_concomitant_medications (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  cmtrt      text,  -- Medication Name
  cmindc     text,  -- Indication
  cmdose     numeric,  -- Dose
  cmdosu     text,  -- Dose Unit
  cmroute    text,  -- Route
  cmstdtc    date,  -- Start Date
  cmendtc    date,  -- End Date
  cmongo     boolean  -- Ongoing
);

-- F11_Recurrence_Assessment_CT
CREATE TABLE IF NOT EXISTS f11_recurrence_assessment_ct (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  visit      text,  -- Visit Name
  rcdtc      date,  -- Assessment Date
  rcct       text,  -- CT Scan Done
  rcctdtc    date,  -- CT Scan Date
  rcyn       text,  -- Recurrence Confirmed
  rcrecdt    date,  -- Date of Recurrence
  rcsite     text,  -- Site of Recurrence
  rcmeth     text  -- How Detected
);

-- F12_End_of_Study_Survival
CREATE TABLE IF NOT EXISTS f12_end_of_study_survival (
  row_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  usubjid    text,  -- Unique Subject ID
  dsstdtc    date,  -- Study End Date
  dsdecod    text,  -- Study Follow-up Status
  dsreas     text,  -- Primary Reason for Discontinuation
  dstxrsn    text,  -- Study Treatment Discontinuation Reason
  dslstdtc   date,  -- Date of Last Dose
  dslcdtc    date,  -- Date of Last Contact
  dssurv     text,  -- Survival Status
  dthdtc     date,  -- Date of Death
  dthcaus    text  -- Cause of Death
);



-- Check: list the 12 tables and their column counts (each count includes row_id)
SELECT table_name, count(*) AS columns
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name LIKE 'f__\_%'
GROUP BY table_name
ORDER BY table_name;