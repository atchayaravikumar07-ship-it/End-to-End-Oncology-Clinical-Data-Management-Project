-- =====================================================================
-- COLO-ADJ-001 : PostgreSQL table build script (simulated study)
-- One table per eCRF form (F01 to F12). Built from the CRF design workbook.
--
-- BEFORE YOU RUN THIS:
--   1. In pgAdmin, right-click Databases > Create > Database, name it colo_adj_001.
--   2. Open the Query Tool on that database and run this whole script (F5).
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

-- Column comments (visible in pgAdmin)
COMMENT ON COLUMN f01_demographics.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f01_demographics.rficdtc IS 'Informed consent date';
COMMENT ON COLUMN f01_demographics.brthdtc IS 'Date of birth';
COMMENT ON COLUMN f01_demographics.sex IS 'Sex';
COMMENT ON COLUMN f01_demographics.race IS 'Race';
COMMENT ON COLUMN f01_demographics.height IS 'Height';
COMMENT ON COLUMN f02_inclusion_exclusion.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f02_inclusion_exclusion.iedtc IS 'Eligibility Assessment Date';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc01 IS 'Age 18 or older at informed consent';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc02 IS 'Stage II colon adenocarcinoma (histology confirmed)';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc03 IS 'Tumor completely removed by surgery';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc04 IS 'ECOG 0 or 1';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc05 IS 'Randomization within 8 weeks after surgery';
COMMENT ON COLUMN f02_inclusion_exclusion.ieinc06 IS 'Written informed consent';
COMMENT ON COLUMN f02_inclusion_exclusion.ieexc01 IS 'Stage I, III or IV disease';
COMMENT ON COLUMN f02_inclusion_exclusion.ieexc02 IS 'Rectal cancer';
COMMENT ON COLUMN f02_inclusion_exclusion.ieexc03 IS 'Previous chemo or radiotherapy for this cancer';
COMMENT ON COLUMN f02_inclusion_exclusion.ieexc04 IS 'Another active cancer';
COMMENT ON COLUMN f02_inclusion_exclusion.ieexc05 IS 'Pregnant or breastfeeding';
COMMENT ON COLUMN f03_baseline_cancer.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f03_baseline_cancer.mhcell IS 'Histology Type';
COMMENT ON COLUMN f03_baseline_cancer.mhdtc IS 'Date of Original Diagnosis';
COMMENT ON COLUMN f03_baseline_cancer.mhloc IS 'Tumor Anatomical Location';
COMMENT ON COLUMN f03_baseline_cancer.mhstage IS 'Stage II Substage';
COMMENT ON COLUMN f03_baseline_cancer.mht4fl IS 'T4 Tumor Status';
COMMENT ON COLUMN f03_baseline_cancer.mhgradfl IS 'Poorly Differentiated Histology';
COMMENT ON COLUMN f03_baseline_cancer.mhvnsvfl IS 'Vascular Invasion Present?';
COMMENT ON COLUMN f03_baseline_cancer.mhlympfl IS 'Lymphatic Invasion Present?';
COMMENT ON COLUMN f03_baseline_cancer.mhprnfl IS 'Perineural Invasion Present?';
COMMENT ON COLUMN f03_baseline_cancer.mhobstfl IS 'Bowel Obstruction at Initial Presentation';
COMMENT ON COLUMN f03_baseline_cancer.mhperffl IS 'Tumor Perforation at Initial Presentation';
COMMENT ON COLUMN f03_baseline_cancer.mhmsr IS 'MMR/MSI Biomarker Status';
COMMENT ON COLUMN f04_surgery_pathology.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f04_surgery_pathology.prdtc IS 'Date of Surgery';
COMMENT ON COLUMN f04_surgery_pathology.prtrt IS 'Surgical Procedure Type';
COMMENT ON COLUMN f04_surgery_pathology.prappr IS 'Operative Approach';
COMMENT ON COLUMN f04_surgery_pathology.prmarg IS 'Resection Margin Status';
COMMENT ON COLUMN f04_surgery_pathology.prlnum IS 'Total Lymph Nodes Examined';
COMMENT ON COLUMN f04_surgery_pathology.prlnpos IS 'Number of Positive Lymph Nodes';
COMMENT ON COLUMN f04_surgery_pathology.prpathdtc IS 'Pathology Report Date';
COMMENT ON COLUMN f05_randomization.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f05_randomization.randdtc IS 'Randomization Date';
COMMENT ON COLUMN f05_randomization.randstrat IS 'Assigned Stratification Factor (Stratum)';
COMMENT ON COLUMN f05_randomization.arm IS 'Assigned Treatment Arm';
COMMENT ON COLUMN f05_randomization.randelig IS 'Eligibility Confirmed';
COMMENT ON COLUMN f06_vital_signs_ecog.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f06_vital_signs_ecog.visit IS 'Visit Name';
COMMENT ON COLUMN f06_vital_signs_ecog.vsdtc IS 'Visit Date';
COMMENT ON COLUMN f06_vital_signs_ecog.vsstat IS 'All Vital Signs Not Done';
COMMENT ON COLUMN f06_vital_signs_ecog.sysbp IS 'Systolic Blood Pressure';
COMMENT ON COLUMN f06_vital_signs_ecog.diabp IS 'Diastolic Blood Pressure';
COMMENT ON COLUMN f06_vital_signs_ecog.hr IS 'Heart Rate';
COMMENT ON COLUMN f06_vital_signs_ecog.temp IS 'Body Temperature';
COMMENT ON COLUMN f06_vital_signs_ecog.weight IS 'Weight (per visit)';
COMMENT ON COLUMN f06_vital_signs_ecog.ecog IS 'ECOG Performance Status';
COMMENT ON COLUMN f07_safety_labs_cea.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f07_safety_labs_cea.visit IS 'Visit Name';
COMMENT ON COLUMN f07_safety_labs_cea.lbdtc IS 'Collection Date';
COMMENT ON COLUMN f07_safety_labs_cea.lbtest IS 'Laboratory Test';
COMMENT ON COLUMN f07_safety_labs_cea.lbstat IS 'Test Not Done';
COMMENT ON COLUMN f07_safety_labs_cea.lborres IS 'Result';
COMMENT ON COLUMN f07_safety_labs_cea.lborresu IS 'Unit';
COMMENT ON COLUMN f07_safety_labs_cea.lbnrlo IS 'Normal Range Low';
COMMENT ON COLUMN f07_safety_labs_cea.lbnrhi IS 'Normal Range High';
COMMENT ON COLUMN f08_study_drug_exposure.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f08_study_drug_exposure.excycle IS 'Treatment Cycle Number';
COMMENT ON COLUMN f08_study_drug_exposure.exstdtc IS 'Cycle Start Date';
COMMENT ON COLUMN f08_study_drug_exposure.expldose IS 'Planned Dose per Administration';
COMMENT ON COLUMN f08_study_drug_exposure.exdose IS 'Actual Dose per Administration';
COMMENT ON COLUMN f08_study_drug_exposure.exdays IS 'Total Days Taken in Cycle';
COMMENT ON COLUMN f08_study_drug_exposure.exmod IS 'Dose Modification Status';
COMMENT ON COLUMN f08_study_drug_exposure.exredose IS 'Reduced Dose Amount';
COMMENT ON COLUMN f08_study_drug_exposure.exdelay IS 'Duration of Delay';
COMMENT ON COLUMN f08_study_drug_exposure.exreas IS 'Primary Reason for Modification';
COMMENT ON COLUMN f09_adverse_events.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f09_adverse_events.aeterm IS 'Adverse Event Term';
COMMENT ON COLUMN f09_adverse_events.aestdtc IS 'AE Start Date';
COMMENT ON COLUMN f09_adverse_events.aeendtc IS 'AE End Date';
COMMENT ON COLUMN f09_adverse_events.aeongo IS 'Ongoing';
COMMENT ON COLUMN f09_adverse_events.aetoxgr IS 'CTCAE Grade';
COMMENT ON COLUMN f09_adverse_events.aeser IS 'Serious';
COMMENT ON COLUMN f09_adverse_events.aesdth IS 'Seriousness: Death';
COMMENT ON COLUMN f09_adverse_events.aeshosp IS 'Seriousness: Hospitalization';
COMMENT ON COLUMN f09_adverse_events.aeslife IS 'Seriousness: Life-threatening';
COMMENT ON COLUMN f09_adverse_events.aesdisab IS 'Seriousness: Disability';
COMMENT ON COLUMN f09_adverse_events.aescong IS 'Seriousness: Congenital anomaly';
COMMENT ON COLUMN f09_adverse_events.aesmie IS 'Seriousness: Other medically important';
COMMENT ON COLUMN f09_adverse_events.aerel IS 'Relationship to Study Drug';
COMMENT ON COLUMN f09_adverse_events.aeacn IS 'Action Taken';
COMMENT ON COLUMN f09_adverse_events.aeout IS 'Outcome';
COMMENT ON COLUMN f10_concomitant_medications.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f10_concomitant_medications.cmtrt IS 'Medication Name';
COMMENT ON COLUMN f10_concomitant_medications.cmindc IS 'Indication';
COMMENT ON COLUMN f10_concomitant_medications.cmdose IS 'Dose';
COMMENT ON COLUMN f10_concomitant_medications.cmdosu IS 'Dose Unit';
COMMENT ON COLUMN f10_concomitant_medications.cmroute IS 'Route';
COMMENT ON COLUMN f10_concomitant_medications.cmstdtc IS 'Start Date';
COMMENT ON COLUMN f10_concomitant_medications.cmendtc IS 'End Date';
COMMENT ON COLUMN f10_concomitant_medications.cmongo IS 'Ongoing';
COMMENT ON COLUMN f11_recurrence_assessment_ct.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f11_recurrence_assessment_ct.visit IS 'Visit Name';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcdtc IS 'Assessment Date';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcct IS 'CT Scan Done';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcctdtc IS 'CT Scan Date';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcyn IS 'Recurrence Confirmed';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcrecdt IS 'Date of Recurrence';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcsite IS 'Site of Recurrence';
COMMENT ON COLUMN f11_recurrence_assessment_ct.rcmeth IS 'How Detected';
COMMENT ON COLUMN f12_end_of_study_survival.usubjid IS 'Unique Subject ID';
COMMENT ON COLUMN f12_end_of_study_survival.dsstdtc IS 'Study End Date';
COMMENT ON COLUMN f12_end_of_study_survival.dsdecod IS 'Study Follow-up Status';
COMMENT ON COLUMN f12_end_of_study_survival.dsreas IS 'Primary Reason for Discontinuation';
COMMENT ON COLUMN f12_end_of_study_survival.dstxrsn IS 'Study Treatment Discontinuation Reason';
COMMENT ON COLUMN f12_end_of_study_survival.dslstdtc IS 'Date of Last Dose';
COMMENT ON COLUMN f12_end_of_study_survival.dslcdtc IS 'Date of Last Contact';
COMMENT ON COLUMN f12_end_of_study_survival.dssurv IS 'Survival Status';
COMMENT ON COLUMN f12_end_of_study_survival.dthdtc IS 'Date of Death';
COMMENT ON COLUMN f12_end_of_study_survival.dthcaus IS 'Cause of Death';

-- Check: list the 12 tables and their column counts (each count includes row_id)
SELECT table_name, count(*) AS columns
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name LIKE 'f__\_%'
GROUP BY table_name
ORDER BY table_name;
