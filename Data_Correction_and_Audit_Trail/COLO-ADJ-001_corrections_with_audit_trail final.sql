-- =====================================================================
-- COLO-ADJ-001 : Data corrections with audit trail (simulated site responses)
-- Applies the corrections agreed in the query log to the real tables (public schema).
-- Every change is written to audit_trail first (old value, new value, query ID, reason).
--
-- All corrections are simulated. No source documents or laboratory reports exist.
-- =====================================================================
SET search_path TO public;

CREATE TABLE IF NOT EXISTS audit_trail (
  change_id   bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  changed_at  timestamp DEFAULT now(),
  query_ids   text,
  table_name  text,
  usubjid     text,
  record      text,
  column_name text,
  old_value   text,
  new_value   text,
  reason      text,
  changed_by  text DEFAULT 'data manager (simulated site)'
);

-- Q001 | EC001 | COLO-ADJ-001-003
-- AE 'Headache' ends 2023-09-19, before it starts (2023-09-22)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q001', 'f09_adverse_events', 'COLO-ADJ-001-003', 'aeterm=Headache; aestdtc=2023-09-22', 'aeendtc', CAST(aeendtc AS text), '2023-09-28', 'Simulated response: aeendtc changed from 2023-09-19 to 2023-09-28. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-003' AND aeterm = 'Headache' AND aestdtc = '2023-09-22';
UPDATE f09_adverse_events SET aeendtc = '2023-09-28' WHERE usubjid = 'COLO-ADJ-001-003' AND aeterm = 'Headache' AND aestdtc = '2023-09-22';

-- Q002 | EC002 | COLO-ADJ-001-004
-- AE 'Nausea' marked Serious = Yes with no seriousness box ticked
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q002', 'f09_adverse_events', 'COLO-ADJ-001-004', 'aeterm=Nausea; aestdtc=2023-08-09', 'aeser', CAST(aeser AS text), 'No', 'Simulated response: aeser changed from Yes to No. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-004' AND aeterm = 'Nausea' AND aestdtc = '2023-08-09';
UPDATE f09_adverse_events SET aeser = 'No' WHERE usubjid = 'COLO-ADJ-001-004' AND aeterm = 'Nausea' AND aestdtc = '2023-08-09';

-- Q003 | EC003 | COLO-ADJ-001-005
-- AE 'Headache' graded 5 but outcome is Recovered and no death date on F12
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q003', 'f09_adverse_events', 'COLO-ADJ-001-005', 'aeterm=Headache; aestdtc=2023-06-19', 'aetoxgr', CAST(aetoxgr AS text), '1', 'Simulated response: aetoxgr changed from 5 to 1. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-005' AND aeterm = 'Headache' AND aestdtc = '2023-06-19';
UPDATE f09_adverse_events SET aetoxgr = '1' WHERE usubjid = 'COLO-ADJ-001-005' AND aeterm = 'Headache' AND aestdtc = '2023-06-19';

-- Q004 | EC004a | COLO-ADJ-001-008
-- Screening vital signs dated 2023-04-26, two days before consent (2023-04-28)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q004', 'f06_vital_signs_ecog', 'COLO-ADJ-001-008', 'visit=Screening', 'vsdtc', CAST(vsdtc AS text), '2023-04-29', 'Simulated response: vsdtc changed from 2023-04-26 to 2023-04-29. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-008' AND visit = 'Screening';
UPDATE f06_vital_signs_ecog SET vsdtc = '2023-04-29' WHERE usubjid = 'COLO-ADJ-001-008' AND visit = 'Screening';

-- Q005, Q061 | EC004b | COLO-ADJ-001-011
-- Screening ALT dated 2023-05-17, two days before consent
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q005, Q061', 'f07_safety_labs_cea', 'COLO-ADJ-001-011', 'visit=Screening; lbtest=ALT', 'lbdtc', CAST(lbdtc AS text), '2023-05-20', 'Simulated response: lbdtc changed from 2023-05-17 to 2023-05-20. Corrected after review of the subject''s other CRF data.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-011' AND visit = 'Screening' AND lbtest = 'ALT';
UPDATE f07_safety_labs_cea SET lbdtc = '2023-05-20' WHERE usubjid = 'COLO-ADJ-001-011' AND visit = 'Screening' AND lbtest = 'ALT';

-- Q006 | EC005 | COLO-ADJ-001-013
-- Surgery dated 2023-06-13, after randomization (2023-06-08)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q006', 'f04_surgery_pathology', 'COLO-ADJ-001-013', 'subject record', 'prdtc', CAST(prdtc AS text), '2023-05-13', 'Simulated response: prdtc changed from 2023-06-13 to 2023-05-13, prpathdtc changed from 2023-06-20 to 2023-05-19. Corrected after review of the subject''s other CRF data.' FROM f04_surgery_pathology WHERE usubjid = 'COLO-ADJ-001-013';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q006', 'f04_surgery_pathology', 'COLO-ADJ-001-013', 'subject record', 'prpathdtc', CAST(prpathdtc AS text), '2023-05-19', 'Simulated response: prdtc changed from 2023-06-13 to 2023-05-13, prpathdtc changed from 2023-06-20 to 2023-05-19. Corrected after review of the subject''s other CRF data.' FROM f04_surgery_pathology WHERE usubjid = 'COLO-ADJ-001-013';
UPDATE f04_surgery_pathology SET prdtc = '2023-05-13', prpathdtc = '2023-05-19' WHERE usubjid = 'COLO-ADJ-001-013';

-- Q008 | EC007 | COLO-ADJ-001-006
-- Recurrence date set to 2023-04-10, before randomization (2023-04-20)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q008', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-006', 'visit=Month 18', 'rcrecdt', CAST(rcrecdt AS text), '2024-10-09', 'Simulated response: rcrecdt changed from 2023-04-10 to 2024-10-09; rcrecdt changed from 2023-04-10 to 2024-10-09. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-006' AND visit = 'Month 18';
UPDATE f11_recurrence_assessment_ct SET rcrecdt = '2024-10-09' WHERE usubjid = 'COLO-ADJ-001-006' AND visit = 'Month 18';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q008', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-006', 'visit=Month 24', 'rcrecdt', CAST(rcrecdt AS text), '2024-10-09', 'Simulated response: rcrecdt changed from 2023-04-10 to 2024-10-09; rcrecdt changed from 2023-04-10 to 2024-10-09. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-006' AND visit = 'Month 24';
UPDATE f11_recurrence_assessment_ct SET rcrecdt = '2024-10-09' WHERE usubjid = 'COLO-ADJ-001-006' AND visit = 'Month 24';

-- Q009, Q047 | EC008 | COLO-ADJ-001-016
-- Observation-arm (Arm B) subject has a study drug record for cycle 1
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q009, Q047', 'f08_study_drug_exposure', 'COLO-ADJ-001-016', 'excycle=1', '(record deleted)', 'record present', 'record removed', 'Simulated response: the extra record was removed. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE row_id = (SELECT MAX(row_id) FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-016' AND excycle = 1);
DELETE FROM f08_study_drug_exposure WHERE row_id = (SELECT MAX(row_id) FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-016' AND excycle = 1);

-- Q010 | EC009 | COLO-ADJ-001-017
-- Arm A subject has no study drug records at all
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 1, '2023-07-11', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=1', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 2, '2023-08-01', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=2', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 3, '2023-08-22', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=3', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 4, '2023-09-12', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=4', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 5, '2023-10-03', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=5', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 6, '2023-10-24', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=6', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 7, '2023-11-14', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=7', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-017', 8, '2023-12-05', 2000, 2000, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q010', 'f08_study_drug_exposure', 'COLO-ADJ-001-017', 'excycle=8', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.');
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q010', 'f12_end_of_study_survival', 'COLO-ADJ-001-017', 'subject record', 'dslstdtc', CAST(dslstdtc AS text), '2023-12-18', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from NULL to 2023-12-18. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-017';
UPDATE f12_end_of_study_survival SET dslstdtc = '2023-12-18' WHERE usubjid = 'COLO-ADJ-001-017';

-- Q011 | EC010 | COLO-ADJ-001-023
-- Last dose date 2023-11-01, but cycles 5 to 8 start after it
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q011', 'f12_end_of_study_survival', 'COLO-ADJ-001-023', 'subject record', 'dslstdtc', CAST(dslstdtc AS text), '2024-01-24', 'Simulated response: dslstdtc changed from 2023-11-01 to 2024-01-24. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-023';
UPDATE f12_end_of_study_survival SET dslstdtc = '2024-01-24' WHERE usubjid = 'COLO-ADJ-001-023';

-- Q012 | EC011 | COLO-ADJ-001-007
-- Vital signs record dated 2025-01-20, after death (2025-01-06)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q012', 'f06_vital_signs_ecog', 'COLO-ADJ-001-007', 'visit=Month 24', '(record deleted)', 'record present', 'record removed', 'Simulated response: the extra record was removed. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-007' AND visit = 'Month 24';
DELETE FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-007' AND visit = 'Month 24';

-- Q014 | EC012 | COLO-ADJ-001-025
-- Poorly differentiated histology = Yes but stratum is Not high-risk
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q014', 'f03_baseline_cancer', 'COLO-ADJ-001-025', 'subject record', 'mhgradfl', CAST(mhgradfl AS text), 'No', 'Simulated response: mhgradfl changed from Yes to No. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-025';
UPDATE f03_baseline_cancer SET mhgradfl = 'No' WHERE usubjid = 'COLO-ADJ-001-025';

-- Q015 | EC013 | COLO-ADJ-001-031
-- T4 = Yes with substage IIA (stratum set to High-risk)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q015', 'f03_baseline_cancer', 'COLO-ADJ-001-031', 'subject record', 'mht4fl', CAST(mht4fl AS text), 'No', 'Simulated response: mht4fl changed from Yes to No; randstrat changed from High-risk to Not high-risk. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-031';
UPDATE f03_baseline_cancer SET mht4fl = 'No' WHERE usubjid = 'COLO-ADJ-001-031';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q015', 'f05_randomization', 'COLO-ADJ-001-031', 'subject record', 'randstrat', CAST(randstrat AS text), 'Not high-risk', 'Simulated response: mht4fl changed from Yes to No; randstrat changed from High-risk to Not high-risk. Corrected after review of the subject''s other CRF data.' FROM f05_randomization WHERE usubjid = 'COLO-ADJ-001-031';
UPDATE f05_randomization SET randstrat = 'Not high-risk' WHERE usubjid = 'COLO-ADJ-001-031';

-- Q016 | EC014 | COLO-ADJ-001-019
-- One positive lymph node recorded in a Stage II patient
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q016', 'f04_surgery_pathology', 'COLO-ADJ-001-019', 'subject record', 'prlnpos', CAST(prlnpos AS text), '0', 'Simulated response: prlnpos changed from 1 to 0. Corrected after review of the subject''s other CRF data.' FROM f04_surgery_pathology WHERE usubjid = 'COLO-ADJ-001-019';
UPDATE f04_surgery_pathology SET prlnpos = 0 WHERE usubjid = 'COLO-ADJ-001-019';

-- Q019 | EC016 | COLO-ADJ-001-028
-- Date of birth 2007-09-16: age 16 at consent
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q019', 'f01_demographics', 'COLO-ADJ-001-028', 'subject record', 'brthdtc', CAST(brthdtc AS text), '1970-12-08', 'Simulated response: brthdtc changed from 2007-09-16 to 1970-12-08. Corrected after review of the subject''s other CRF data.' FROM f01_demographics WHERE usubjid = 'COLO-ADJ-001-028';
UPDATE f01_demographics SET brthdtc = '1970-12-08' WHERE usubjid = 'COLO-ADJ-001-028';

-- Q020 | EC017 | COLO-ADJ-001-033
-- Recurrence = Yes at Month 12 with no recurrence date, site or method
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q020', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-033', 'visit=Month 12', 'rcyn', CAST(rcyn AS text), 'No', 'Simulated response: rcyn changed from Yes to No. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-033' AND visit = 'Month 12';
UPDATE f11_recurrence_assessment_ct SET rcyn = 'No' WHERE usubjid = 'COLO-ADJ-001-033' AND visit = 'Month 12';

-- Q021 | EC018 | COLO-ADJ-001-034
-- ECOG recorded as 6 at Month 6
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q021', 'f06_vital_signs_ecog', 'COLO-ADJ-001-034', 'visit=Month 6', 'ecog', CAST(ecog AS text), '0', 'Simulated response: ecog changed from 6 to 0. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-034' AND visit = 'Month 6';
UPDATE f06_vital_signs_ecog SET ecog = '0' WHERE usubjid = 'COLO-ADJ-001-034' AND visit = 'Month 6';

-- Q022, Q067 | EC019 | COLO-ADJ-001-035
-- Month 6 ALT result is blank and the test is not marked not done
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q022, Q067', 'f07_safety_labs_cea', 'COLO-ADJ-001-035', 'visit=Month 6; lbtest=ALT', 'lborres', CAST(lborres AS text), '22', 'Simulated response: lborres changed from NULL to 22. Corrected after review of the subject''s other CRF data.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-035' AND visit = 'Month 6' AND lbtest = 'ALT';
UPDATE f07_safety_labs_cea SET lborres = 22 WHERE usubjid = 'COLO-ADJ-001-035' AND visit = 'Month 6' AND lbtest = 'ALT';

-- Q023 | EC020 | COLO-ADJ-001-041
-- Systolic blood pressure 300 at Month 12
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q023', 'f06_vital_signs_ecog', 'COLO-ADJ-001-041', 'visit=Month 12', 'sysbp', CAST(sysbp AS text), '111', 'Simulated response: sysbp changed from 300 to 111. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-041' AND visit = 'Month 12';
UPDATE f06_vital_signs_ecog SET sysbp = 111 WHERE usubjid = 'COLO-ADJ-001-041' AND visit = 'Month 12';

-- Q024 | EC021 | COLO-ADJ-001-042
-- Resection margin R1 while recorded as completely resected
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q024', 'f04_surgery_pathology', 'COLO-ADJ-001-042', 'subject record', 'prmarg', CAST(prmarg AS text), 'R0', 'Simulated response: prmarg changed from R1 to R0. Corrected after review of the subject''s other CRF data.' FROM f04_surgery_pathology WHERE usubjid = 'COLO-ADJ-001-042';
UPDATE f04_surgery_pathology SET prmarg = 'R0' WHERE usubjid = 'COLO-ADJ-001-042';

-- Q025, Q038 | EC022 | COLO-ADJ-001-046
-- Cycle 3 is Reduced (dose lowered) but the reduced dose amount is blank
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q025, Q038', 'f08_study_drug_exposure', 'COLO-ADJ-001-046', 'excycle=3', 'exdose', CAST(exdose AS text), '1750', 'Simulated response: exdose changed from 1400 to 1750, exmod changed from Reduced to None, exreas changed from Adverse event to NULL. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-046' AND excycle = 3;
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q025, Q038', 'f08_study_drug_exposure', 'COLO-ADJ-001-046', 'excycle=3', 'exmod', CAST(exmod AS text), 'None', 'Simulated response: exdose changed from 1400 to 1750, exmod changed from Reduced to None, exreas changed from Adverse event to NULL. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-046' AND excycle = 3;
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q025, Q038', 'f08_study_drug_exposure', 'COLO-ADJ-001-046', 'excycle=3', 'exreas', CAST(exreas AS text), 'NULL', 'Simulated response: exdose changed from 1400 to 1750, exmod changed from Reduced to None, exreas changed from Adverse event to NULL. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-046' AND excycle = 3;
UPDATE f08_study_drug_exposure SET exdose = 1750, exmod = 'None', exreas = NULL WHERE usubjid = 'COLO-ADJ-001-046' AND excycle = 3;

-- Q026 | EC023 | COLO-ADJ-001-038
-- Withdrew consent with no reason recorded
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q026', 'f12_end_of_study_survival', 'COLO-ADJ-001-038', 'subject record', 'dsreas', CAST(dsreas AS text), 'Patient decision', 'Simulated response: dsreas changed from NULL to Patient decision. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-038';
UPDATE f12_end_of_study_survival SET dsreas = 'Patient decision' WHERE usubjid = 'COLO-ADJ-001-038';

-- Q027 | EC024 | COLO-ADJ-001-048
-- AE 'Headache' starts 2024-02-08, before randomization (2024-02-10)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q027', 'f09_adverse_events', 'COLO-ADJ-001-048', 'aeterm=Headache; aestdtc=2024-02-08', 'aestdtc', CAST(aestdtc AS text), '2024-10-16', 'Simulated response: aestdtc changed from 2024-02-08 to 2024-10-16, aeendtc changed from 2024-02-11 to 2024-10-20. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-048' AND aeterm = 'Headache' AND aestdtc = '2024-02-08';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q027', 'f09_adverse_events', 'COLO-ADJ-001-048', 'aeterm=Headache; aestdtc=2024-02-08', 'aeendtc', CAST(aeendtc AS text), '2024-10-20', 'Simulated response: aestdtc changed from 2024-02-08 to 2024-10-16, aeendtc changed from 2024-02-11 to 2024-10-20. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-048' AND aeterm = 'Headache' AND aestdtc = '2024-02-08';
UPDATE f09_adverse_events SET aestdtc = '2024-10-16', aeendtc = '2024-10-20' WHERE usubjid = 'COLO-ADJ-001-048' AND aeterm = 'Headache' AND aestdtc = '2024-02-08';

-- Q028 | EC025 | COLO-ADJ-001-052
-- Cycle 3 recorded twice
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q028', 'f08_study_drug_exposure', 'COLO-ADJ-001-052', 'excycle=3', '(record deleted)', 'record present', 'record removed', 'Simulated response: the extra record was removed. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE row_id = (SELECT MAX(row_id) FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-052' AND excycle = 3);
DELETE FROM f08_study_drug_exposure WHERE row_id = (SELECT MAX(row_id) FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-052' AND excycle = 3);

-- Q030 | EC026 | COLO-ADJ-001-049
-- CT scan not done at Month 12
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q030', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-049', 'visit=Month 12', 'rcct', CAST(rcct AS text), 'Yes', 'Simulated response: rcct changed from No to Yes, rcctdtc changed from NULL to 2025-02-21. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-049' AND visit = 'Month 12';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q030', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-049', 'visit=Month 12', 'rcctdtc', CAST(rcctdtc AS text), '2025-02-21', 'Simulated response: rcct changed from No to Yes, rcctdtc changed from NULL to 2025-02-21. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-049' AND visit = 'Month 12';
UPDATE f11_recurrence_assessment_ct SET rcct = 'Yes', rcctdtc = '2025-02-21' WHERE usubjid = 'COLO-ADJ-001-049' AND visit = 'Month 12';

-- Q032 | EC028 | COLO-ADJ-001-056
-- T4 = No but substage recorded as IIB
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q032', 'f03_baseline_cancer', 'COLO-ADJ-001-056', 'subject record', 'mhstage', CAST(mhstage AS text), 'IIA', 'Simulated response: mhstage changed from IIB to IIA. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-056';
UPDATE f03_baseline_cancer SET mhstage = 'IIA' WHERE usubjid = 'COLO-ADJ-001-056';

-- Q033 | EC029 | COLO-ADJ-001-013
-- Poorly differentiated histology = Unknown while stratum is Not high-risk
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q033', 'f03_baseline_cancer', 'COLO-ADJ-001-013', 'subject record', 'mhgradfl', CAST(mhgradfl AS text), 'No', 'Simulated response: mhgradfl changed from Unknown to No. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-013';
UPDATE f03_baseline_cancer SET mhgradfl = 'No' WHERE usubjid = 'COLO-ADJ-001-013';

-- Q034 | EC030 | COLO-ADJ-001-053
-- Diagnosis date 2024-02-17 is after surgery (2024-02-12)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q034', 'f03_baseline_cancer', 'COLO-ADJ-001-053', 'subject record', 'mhdtc', CAST(mhdtc AS text), '2024-01-24', 'Simulated response: mhdtc changed from 2024-02-17 to 2024-01-24. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-053';
UPDATE f03_baseline_cancer SET mhdtc = '2024-01-24' WHERE usubjid = 'COLO-ADJ-001-053';

-- Q035 | EC031 | COLO-ADJ-001-055
-- Diastolic 144 not lower than systolic 134 at Month 18
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q035', 'f06_vital_signs_ecog', 'COLO-ADJ-001-055', 'visit=Month 18', 'diabp', CAST(diabp AS text), '84', 'Simulated response: diabp changed from 144 to 84. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-055' AND visit = 'Month 18';
UPDATE f06_vital_signs_ecog SET diabp = 84 WHERE usubjid = 'COLO-ADJ-001-055' AND visit = 'Month 18';

-- Q036 | EC032 | COLO-ADJ-001-057
-- Month 6 weight blank and vital signs not marked not done
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q036', 'f06_vital_signs_ecog', 'COLO-ADJ-001-057', 'visit=Month 6', 'weight', CAST(weight AS text), '79', 'Simulated response: weight changed from NULL to 79. Corrected after review of the subject''s other CRF data.' FROM f06_vital_signs_ecog WHERE usubjid = 'COLO-ADJ-001-057' AND visit = 'Month 6';
UPDATE f06_vital_signs_ecog SET weight = 79 WHERE usubjid = 'COLO-ADJ-001-057' AND visit = 'Month 6';

-- Q037, Q069 | EC033 | COLO-ADJ-001-060
-- Hemoglobin recorded in U/L at Month 12
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q037, Q069', 'f07_safety_labs_cea', 'COLO-ADJ-001-060', 'visit=Month 12; lbtest=Hemoglobin', 'lborresu', CAST(lborresu AS text), 'g/dL', 'Simulated response: lborresu changed from U/L to g/dL. Corrected after review of the subject''s other CRF data.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-060' AND visit = 'Month 12' AND lbtest = 'Hemoglobin';
UPDATE f07_safety_labs_cea SET lborresu = 'g/dL' WHERE usubjid = 'COLO-ADJ-001-060' AND visit = 'Month 12' AND lbtest = 'Hemoglobin';

-- Q039 | EC035 | COLO-ADJ-001-004
-- Cycle 1 starts 2023-04-13, not on randomization date (2023-04-11)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q039', 'f08_study_drug_exposure', 'COLO-ADJ-001-004', 'excycle=1', 'exstdtc', CAST(exstdtc AS text), '2023-04-11', 'Simulated response: exstdtc changed from 2023-04-13 to 2023-04-11. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-004' AND excycle = 1;
UPDATE f08_study_drug_exposure SET exstdtc = '2023-04-11' WHERE usubjid = 'COLO-ADJ-001-004' AND excycle = 1;

-- Q040 | EC036 | COLO-ADJ-001-008
-- Arm A subject has Not applicable (observation arm) as AE relationship
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q040', 'f09_adverse_events', 'COLO-ADJ-001-008', 'aeterm=Fatigue; aestdtc=2023-05-25', 'aerel', CAST(aerel AS text), 'Related', 'Simulated response: aerel changed from Not applicable (observation arm) to Related. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-008' AND aeterm = 'Fatigue' AND aestdtc = '2023-05-25';
UPDATE f09_adverse_events SET aerel = 'Related' WHERE usubjid = 'COLO-ADJ-001-008' AND aeterm = 'Fatigue' AND aestdtc = '2023-05-25';

-- Q041 | EC037 | COLO-ADJ-001-023
-- AE action is Dose reduced but no dose modification on F08
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q041', 'f09_adverse_events', 'COLO-ADJ-001-023', 'aeterm=Stomatitis; aestdtc=2023-12-06', 'aeacn', CAST(aeacn AS text), 'None', 'Simulated response: aeacn changed from Dose reduced to None. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-023' AND aeterm = 'Stomatitis' AND aestdtc = '2023-12-06';
UPDATE f09_adverse_events SET aeacn = 'None' WHERE usubjid = 'COLO-ADJ-001-023' AND aeterm = 'Stomatitis' AND aestdtc = '2023-12-06';

-- Q042 | EC038 | COLO-ADJ-001-062
-- AE 'Constipation' marked ongoing but has an end date
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q042', 'f09_adverse_events', 'COLO-ADJ-001-062', 'aeterm=Constipation; aestdtc=2024-11-11', 'aeongo', CAST(aeongo AS text), 'false', 'Simulated response: aeongo changed from true to false. Corrected after review of the subject''s other CRF data.' FROM f09_adverse_events WHERE usubjid = 'COLO-ADJ-001-062' AND aeterm = 'Constipation' AND aestdtc = '2024-11-11';
UPDATE f09_adverse_events SET aeongo = FALSE WHERE usubjid = 'COLO-ADJ-001-062' AND aeterm = 'Constipation' AND aestdtc = '2024-11-11';

-- Q043 | EC039 | COLO-ADJ-001-063
-- Medication dose entered with no unit
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q043', 'f10_concomitant_medications', 'COLO-ADJ-001-063', 'cmtrt=Paracetamol; cmstdtc=2024-08-12', 'cmdosu', CAST(cmdosu AS text), 'mg', 'Simulated response: cmdosu changed from NULL to mg. Corrected after review of the subject''s other CRF data.' FROM f10_concomitant_medications WHERE usubjid = 'COLO-ADJ-001-063' AND cmtrt = 'Paracetamol' AND cmstdtc = '2024-08-12';
UPDATE f10_concomitant_medications SET cmdosu = 'mg' WHERE usubjid = 'COLO-ADJ-001-063' AND cmtrt = 'Paracetamol' AND cmstdtc = '2024-08-12';

-- Q044 | EC040 | COLO-ADJ-001-066
-- Month 6 CT scan date 2024-12-19 is after the assessment date (2024-12-13)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q044', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-066', 'visit=Month 6', 'rcctdtc', CAST(rcctdtc AS text), '2024-12-13', 'Simulated response: rcctdtc changed from 2024-12-19 to 2024-12-13. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-066' AND visit = 'Month 6';
UPDATE f11_recurrence_assessment_ct SET rcctdtc = '2024-12-13' WHERE usubjid = 'COLO-ADJ-001-066' AND visit = 'Month 6';

-- Q045 | EC042 | COLO-ADJ-001-025
-- Treatment stopped for disease recurrence but no recurrence = Yes on F11
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q045', 'f12_end_of_study_survival', 'COLO-ADJ-001-025', 'subject record', 'dstxrsn', CAST(dstxrsn AS text), 'NULL', 'Simulated response: dstxrsn changed from Disease recurrence to NULL. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-025';
UPDATE f12_end_of_study_survival SET dstxrsn = NULL WHERE usubjid = 'COLO-ADJ-001-025';

-- Q046 | EC043 | COLO-ADJ-001-003
-- Survival status Dead with no death date or cause
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q046', 'f12_end_of_study_survival', 'COLO-ADJ-001-003', 'subject record', 'dssurv', CAST(dssurv AS text), 'Alive', 'Simulated response: dssurv changed from Dead to Alive. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-003';
UPDATE f12_end_of_study_survival SET dssurv = 'Alive' WHERE usubjid = 'COLO-ADJ-001-003';

-- Q048 | EC044 | COLO-ADJ-001-028
-- Arm A subject took study drug but the last dose date is blank
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q048', 'f12_end_of_study_survival', 'COLO-ADJ-001-028', 'subject record', 'dslstdtc', CAST(dslstdtc AS text), '2024-03-08', 'Simulated response: dslstdtc changed from NULL to 2024-03-08. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-028';
UPDATE f12_end_of_study_survival SET dslstdtc = '2024-03-08' WHERE usubjid = 'COLO-ADJ-001-028';

-- Q049 | EC044 | COLO-ADJ-001-034
-- Arm A subject stopped after 5 cycles with no treatment discontinuation reason
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-034', 6, '2024-02-21', 2250, 2250, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q049', 'f08_study_drug_exposure', 'COLO-ADJ-001-034', 'excycle=6', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from 2024-02-13 to 2024-04-16. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-034', 7, '2024-03-13', 2250, 2250, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q049', 'f08_study_drug_exposure', 'COLO-ADJ-001-034', 'excycle=7', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from 2024-02-13 to 2024-04-16. Corrected after review of the subject''s other CRF data.');
INSERT INTO f08_study_drug_exposure (usubjid, excycle, exstdtc, expldose, exdose, exdays, exmod, exredose, exdelay, exreas) VALUES ('COLO-ADJ-001-034', 8, '2024-04-03', 2250, 2250, 14, 'None', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q049', 'f08_study_drug_exposure', 'COLO-ADJ-001-034', 'excycle=8', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from 2024-02-13 to 2024-04-16. Corrected after review of the subject''s other CRF data.');
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q049', 'f12_end_of_study_survival', 'COLO-ADJ-001-034', 'subject record', 'dslstdtc', CAST(dslstdtc AS text), '2024-04-16', 'Simulated response: the missing record was added; the missing record was added; the missing record was added; dslstdtc changed from 2024-02-13 to 2024-04-16. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-034';
UPDATE f12_end_of_study_survival SET dslstdtc = '2024-04-16' WHERE usubjid = 'COLO-ADJ-001-034';

-- Q050 | EC045 | COLO-ADJ-001-005
-- Histology recorded as Other
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q050', 'f03_baseline_cancer', 'COLO-ADJ-001-005', 'subject record', 'mhcell', CAST(mhcell AS text), 'Adenocarcinoma', 'Simulated response: mhcell changed from Other to Adenocarcinoma. Corrected after review of the subject''s other CRF data.' FROM f03_baseline_cancer WHERE usubjid = 'COLO-ADJ-001-005';
UPDATE f03_baseline_cancer SET mhcell = 'Adenocarcinoma' WHERE usubjid = 'COLO-ADJ-001-005';

-- Q051 | EC046 | COLO-ADJ-001-011
-- Eligibility confirmed = No on F05 although every F02 criterion is met
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q051', 'f05_randomization', 'COLO-ADJ-001-011', 'subject record', 'randelig', CAST(randelig AS text), 'Yes', 'Simulated response: randelig changed from No to Yes. Corrected after review of the subject''s other CRF data.' FROM f05_randomization WHERE usubjid = 'COLO-ADJ-001-011';
UPDATE f05_randomization SET randelig = 'Yes' WHERE usubjid = 'COLO-ADJ-001-011';

-- Q052 | EC047a | COLO-ADJ-001-015
-- Month 12 vital signs record missing
INSERT INTO f06_vital_signs_ecog (usubjid, visit, vsdtc, vsstat, sysbp, diabp, hr, temp, weight, ecog) VALUES ('COLO-ADJ-001-015', 'Month 12', '2024-06-30', FALSE, 137, 72, 65, 36.8, 73, '1');
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q052', 'f06_vital_signs_ecog', 'COLO-ADJ-001-015', 'visit=Month 12', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added. Corrected after review of the subject''s other CRF data.');

-- Q053, Q063 | EC047b | COLO-ADJ-001-016
-- Month 18 ALT lab record missing from F07
INSERT INTO f07_safety_labs_cea (usubjid, visit, lbdtc, lbtest, lbstat, lborres, lborresu, lbnrlo, lbnrhi) VALUES ('COLO-ADJ-001-016', 'Month 18', '2024-12-24', 'ALT', FALSE, 21, 'U/L', 7, 56);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q053, Q063', 'f07_safety_labs_cea', 'COLO-ADJ-001-016', 'visit=Month 18; lbtest=ALT', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added. Corrected after review of the subject''s other CRF data.');

-- Q054 | EC048 | COLO-ADJ-001-035
-- Last dose date 2025-11-16 is after the study end date (2025-11-11)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q054', 'f12_end_of_study_survival', 'COLO-ADJ-001-035', 'subject record', 'dslstdtc', CAST(dslstdtc AS text), '2024-04-26', 'Simulated response: dslstdtc changed from 2025-11-16 to 2024-04-26. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-035';
UPDATE f12_end_of_study_survival SET dslstdtc = '2024-04-26' WHERE usubjid = 'COLO-ADJ-001-035';

-- Q055, Q013 | EC049 | COLO-ADJ-001-019
-- Death date 2023-07-26 is before randomization (2023-07-29)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q055, Q013', 'f12_end_of_study_survival', 'COLO-ADJ-001-019', 'subject record', 'dssurv', CAST(dssurv AS text), 'Alive', 'Simulated response: dssurv changed from Dead to Alive, dthdtc changed from 2023-07-26 to NULL, dthcaus changed from Other to NULL. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-019';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q055, Q013', 'f12_end_of_study_survival', 'COLO-ADJ-001-019', 'subject record', 'dthdtc', CAST(dthdtc AS text), 'NULL', 'Simulated response: dssurv changed from Dead to Alive, dthdtc changed from 2023-07-26 to NULL, dthcaus changed from Other to NULL. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-019';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q055, Q013', 'f12_end_of_study_survival', 'COLO-ADJ-001-019', 'subject record', 'dthcaus', CAST(dthcaus AS text), 'NULL', 'Simulated response: dssurv changed from Dead to Alive, dthdtc changed from 2023-07-26 to NULL, dthcaus changed from Other to NULL. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-019';
UPDATE f12_end_of_study_survival SET dssurv = 'Alive', dthdtc = NULL, dthcaus = NULL WHERE usubjid = 'COLO-ADJ-001-019';

-- Q056 | EC050 | COLO-ADJ-001-017
-- Month 12 CT scan done but the scan date is blank
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q056', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-017', 'visit=Month 12', 'rcctdtc', CAST(rcctdtc AS text), '2024-07-14', 'Simulated response: rcctdtc changed from NULL to 2024-07-14. Corrected after review of the subject''s other CRF data.' FROM f11_recurrence_assessment_ct WHERE usubjid = 'COLO-ADJ-001-017' AND visit = 'Month 12';
UPDATE f11_recurrence_assessment_ct SET rcctdtc = '2024-07-14' WHERE usubjid = 'COLO-ADJ-001-017' AND visit = 'Month 12';

-- Q057, Q029 | EC051 | COLO-ADJ-001-022
-- Month 18 recurrence assessment record missing
INSERT INTO f11_recurrence_assessment_ct (usubjid, visit, rcdtc, rcct, rcctdtc, rcyn, rcrecdt, rcsite, rcmeth) VALUES ('COLO-ADJ-001-022', 'Month 18', '2025-02-15', 'Yes', '2025-02-15', 'No', NULL, NULL, NULL);
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q057, Q029', 'f11_recurrence_assessment_ct', 'COLO-ADJ-001-022', 'visit=Month 18', '(record added)', 'record missing', 'record added', 'Simulated response: the missing record was added. Corrected after review of the subject''s other CRF data.');

-- Q058 | EC052 | COLO-ADJ-001-053
-- Cycle 6 is Delayed (7 days) with no reason recorded
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q058', 'f08_study_drug_exposure', 'COLO-ADJ-001-053', 'excycle=6', 'exmod', CAST(exmod AS text), 'None', 'Simulated response: exmod changed from Delayed to None, exdelay changed from 7 to NULL. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-053' AND excycle = 6;
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q058', 'f08_study_drug_exposure', 'COLO-ADJ-001-053', 'excycle=6', 'exdelay', CAST(exdelay AS text), 'NULL', 'Simulated response: exmod changed from Delayed to None, exdelay changed from 7 to NULL. Corrected after review of the subject''s other CRF data.' FROM f08_study_drug_exposure WHERE usubjid = 'COLO-ADJ-001-053' AND excycle = 6;
UPDATE f08_study_drug_exposure SET exmod = 'None', exdelay = NULL WHERE usubjid = 'COLO-ADJ-001-053' AND excycle = 6;

-- Q059 | EC053 | COLO-ADJ-001-031
-- Last contact 2025-11-12 is after the study end date (2025-10-23)
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q059', 'f12_end_of_study_survival', 'COLO-ADJ-001-031', 'subject record', 'dslcdtc', CAST(dslcdtc AS text), '2025-10-23', 'Simulated response: dslcdtc changed from 2025-11-12 to 2025-10-23. Corrected after review of the subject''s other CRF data.' FROM f12_end_of_study_survival WHERE usubjid = 'COLO-ADJ-001-031';
UPDATE f12_end_of_study_survival SET dslcdtc = '2025-10-23' WHERE usubjid = 'COLO-ADJ-001-031';

-- Q031, Q017 | EC027 | COLO-ADJ-001-046
-- 24 positive nodes recorded out of 22 examined
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q031, Q017', 'f04_surgery_pathology', 'COLO-ADJ-001-046', 'subject record', 'prlnpos', CAST(prlnpos AS text), '0', 'Simulated response: prlnpos changed from 24 to 0. Corrected after review of the subject''s other CRF data.' FROM f04_surgery_pathology WHERE usubjid = 'COLO-ADJ-001-046';
UPDATE f04_surgery_pathology SET prlnpos = 0 WHERE usubjid = 'COLO-ADJ-001-046';

-- ---------------------------------------------------------------
-- Reconciliation corrections (the central lab file is treated as the reference)
-- ---------------------------------------------------------------
-- Q066 | LAB-REC | COLO-ADJ-001-034 | Platelets at Month 18: value differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q066', 'f07_safety_labs_cea', 'COLO-ADJ-001-034', 'visit=Month 18; lbtest=Platelets', 'lborres', CAST(lborres AS text), '235.2', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-034' AND visit = 'Month 18' AND lbtest = 'Platelets';
UPDATE f07_safety_labs_cea SET lborres = 235.2 WHERE usubjid = 'COLO-ADJ-001-034' AND visit = 'Month 18' AND lbtest = 'Platelets';

-- Q064 | LAB-REC | COLO-ADJ-001-028 | Total bilirubin at Month 12: value differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q064', 'f07_safety_labs_cea', 'COLO-ADJ-001-028', 'visit=Month 12; lbtest=Total bilirubin', 'lborres', CAST(lborres AS text), '21.6', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-028' AND visit = 'Month 12' AND lbtest = 'Total bilirubin';
UPDATE f07_safety_labs_cea SET lborres = 21.6 WHERE usubjid = 'COLO-ADJ-001-028' AND visit = 'Month 12' AND lbtest = 'Total bilirubin';

-- Q068 | LAB-REC | COLO-ADJ-001-052 | AST at Cycles 2-8: value differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q068', 'f07_safety_labs_cea', 'COLO-ADJ-001-052', 'visit=Cycles 2-8; lbtest=AST', 'lborres', CAST(lborres AS text), '27.5', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-052' AND visit = 'Cycles 2-8' AND lbtest = 'AST';
UPDATE f07_safety_labs_cea SET lborres = 27.5 WHERE usubjid = 'COLO-ADJ-001-052' AND visit = 'Cycles 2-8' AND lbtest = 'AST';

-- Q065 | LAB-REC | COLO-ADJ-001-031 | Total bilirubin at Month 6: value differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q065', 'f07_safety_labs_cea', 'COLO-ADJ-001-031', 'visit=Month 6; lbtest=Total bilirubin', 'lborres', CAST(lborres AS text), '5.1', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-031' AND visit = 'Month 6' AND lbtest = 'Total bilirubin';
UPDATE f07_safety_labs_cea SET lborres = 5.1 WHERE usubjid = 'COLO-ADJ-001-031' AND visit = 'Month 6' AND lbtest = 'Total bilirubin';

-- Q062 | LAB-REC | COLO-ADJ-001-015 | ALT at Month 6: collection date differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q062', 'f07_safety_labs_cea', 'COLO-ADJ-001-015', 'visit=Month 6; lbtest=ALT', 'lbdtc', CAST(lbdtc AS text), '2024-01-02', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-015' AND visit = 'Month 6' AND lbtest = 'ALT';
UPDATE f07_safety_labs_cea SET lbdtc = '2024-01-02' WHERE usubjid = 'COLO-ADJ-001-015' AND visit = 'Month 6' AND lbtest = 'ALT';

-- Q070 | LAB-REC | COLO-ADJ-001-066 | ALT at Randomization/Cycle 1 Day 1: collection date differs
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
SELECT 'Q070', 'f07_safety_labs_cea', 'COLO-ADJ-001-066', 'visit=Randomization/Cycle 1 Day 1; lbtest=ALT', 'lbdtc', CAST(lbdtc AS text), '2024-06-20', 'Simulated response: the CRF differs from the central lab file; the lab file is the reference for this study, so the CRF was corrected to the lab file value.' FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-066' AND visit = 'Randomization/Cycle 1 Day 1' AND lbtest = 'ALT';
UPDATE f07_safety_labs_cea SET lbdtc = '2024-06-20' WHERE usubjid = 'COLO-ADJ-001-066' AND visit = 'Randomization/Cycle 1 Day 1' AND lbtest = 'ALT';

-- Q060 | LAB-REC | COLO-ADJ-001-004 | AST at Randomization/Cycle 1 Day 1: record missing from lab file
INSERT INTO central_lab_file (usubjid, visit, lbtest, lbdtc, lborres, lborresu)
SELECT usubjid, visit, lbtest, lbdtc, lborres, lborresu FROM f07_safety_labs_cea WHERE usubjid = 'COLO-ADJ-001-004' AND visit = 'Randomization/Cycle 1 Day 1' AND lbtest = 'AST';
INSERT INTO audit_trail (query_ids, table_name, usubjid, record, column_name, old_value, new_value, reason)
VALUES ('Q060', 'central_lab_file', 'COLO-ADJ-001-004', 'visit=Randomization/Cycle 1 Day 1; lbtest=AST', '(record added)', 'record missing', 'record added', 'Simulated response: the lab file record was restored from the F07 value (simulated re-transfer); no separate lab report exists.');

-- ---------------------------------------------------------------
-- Not corrected: confirmed as protocol deviations (no data change)
--   Q007 | EC006 | COLO-ADJ-001-015: Surgery 2023-04-16; randomization 2023-06-30 is 75 days later (limit 56)
--   Q018 | EC015 | COLO-ADJ-001-022: Randomized although inclusion criterion 2 (stage II adenocarcinoma) is No
