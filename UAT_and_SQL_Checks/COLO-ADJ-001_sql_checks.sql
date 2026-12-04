-- =====================================================================
-- COLO-ADJ-001 : SQL checks (programmed checks) - one view per edit check
-- Rules follow the final edit check specification (Active checks only).
--
-- HOW TO USE
--   1. Choose the schema first:  SET search_path TO uat;     (UAT test data)
--                                SET search_path TO public;  (simulated study data)
--   2. Run this whole script. It creates the views in that schema.
--   3. List every discrepancy:   SELECT * FROM all_discrepancies ORDER BY check_id, usubjid;
--   4. List one check:           SELECT * FROM chk_ec005;
--
-- Notes
--   * Every check view returns: check_id, usubjid, detail.
--   * Expected visits (v_expected_visit): Screening and Randomization/Cycle 1 Day 1 for all;
--     Cycles 2-8 for Arm A only; Months 6, 12, 18, 24 for all. A visit is not expected if
--     study follow-up ended before its nominal date (randomization + 21, 182, 365, 547, 730 days)
--     or the subject died before that date.
--   * EC044 'treatment discontinued' = Arm A with at least one but fewer than 8 dosed cycles.
-- =====================================================================

-- ---------- helper views ----------
CREATE OR REPLACE VIEW v_subject AS
SELECT d.usubjid, d.rficdtc, d.brthdtc,
       r.randdtc, r.arm, r.randstrat, r.randelig,
       s.prdtc, s.prpathdtc, s.prlnum, s.prlnpos, s.prmarg,
       e.dsstdtc, e.dsdecod, e.dsreas, e.dstxrsn, e.dslstdtc, e.dslcdtc, e.dssurv, e.dthdtc, e.dthcaus,
       COALESCE(e.dthdtc, CASE WHEN e.dsdecod IS NOT NULL AND e.dsdecod <> 'Completed 24 months' THEN e.dsstdtc END) AS fu_end
FROM f01_demographics d
LEFT JOIN f05_randomization r ON r.usubjid = d.usubjid
LEFT JOIN f04_surgery_pathology s ON s.usubjid = d.usubjid
LEFT JOIN f12_end_of_study_survival e ON e.usubjid = d.usubjid;

CREATE OR REPLACE VIEW v_expected_visit AS
SELECT s.usubjid, v.visit
FROM v_subject s
CROSS JOIN (VALUES ('Screening', -9999), ('Randomization/Cycle 1 Day 1', 0), ('Cycles 2-8', 21),
                   ('Month 6', 182), ('Month 12', 365), ('Month 18', 547), ('Month 24', 730)) AS v(visit, offset_days)
WHERE s.randdtc IS NOT NULL
  AND (v.visit <> 'Cycles 2-8' OR s.arm LIKE 'Arm A%')
  AND (s.fu_end IS NULL OR v.offset_days = -9999 OR s.randdtc + v.offset_days <= s.fu_end);

-- ---------- checks ----------
CREATE OR REPLACE VIEW chk_ec001 AS
SELECT 'EC001'::text AS check_id, usubjid, 'AE end date before start date'::text AS detail
FROM f09_adverse_events WHERE aeendtc < aestdtc;

CREATE OR REPLACE VIEW chk_ec002 AS
SELECT 'EC002'::text AS check_id, usubjid, 'Serious answer and seriousness criteria do not match'::text AS detail
FROM f09_adverse_events
WHERE (aeser = 'Yes' AND NOT (COALESCE(aesdth,false) OR COALESCE(aeshosp,false) OR COALESCE(aeslife,false)
                              OR COALESCE(aesdisab,false) OR COALESCE(aescong,false) OR COALESCE(aesmie,false)))
   OR (aeser = 'No'  AND (COALESCE(aesdth,false) OR COALESCE(aeshosp,false) OR COALESCE(aeslife,false)
                              OR COALESCE(aesdisab,false) OR COALESCE(aescong,false) OR COALESCE(aesmie,false)));

CREATE OR REPLACE VIEW chk_ec003 AS
SELECT 'EC003'::text AS check_id, a.usubjid, 'Grade 5 and Fatal outcome do not agree, or death date missing on F12'::text AS detail
FROM f09_adverse_events a
WHERE COALESCE(a.aetoxgr = '5', false) <> COALESCE(a.aeout = 'Fatal', false)
   OR ((a.aetoxgr = '5' OR a.aeout = 'Fatal')
       AND NOT EXISTS (SELECT 1 FROM f12_end_of_study_survival e WHERE e.usubjid = a.usubjid AND e.dthdtc IS NOT NULL));

CREATE OR REPLACE VIEW chk_ec004a AS
SELECT 'EC004a'::text AS check_id, v.usubjid, 'Vital signs visit date before consent date'::text AS detail
FROM f06_vital_signs_ecog v JOIN f01_demographics d ON d.usubjid = v.usubjid WHERE v.vsdtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec004b AS
SELECT 'EC004b'::text AS check_id, l.usubjid, 'Lab collection date before consent date'::text AS detail
FROM f07_safety_labs_cea l JOIN f01_demographics d ON d.usubjid = l.usubjid WHERE l.lbdtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec004c AS
SELECT 'EC004c'::text AS check_id, x.usubjid, 'Study drug cycle starts before randomization or consent'::text AS detail
FROM f08_study_drug_exposure x
JOIN f01_demographics d ON d.usubjid = x.usubjid
JOIN f05_randomization r ON r.usubjid = x.usubjid
WHERE x.exstdtc < r.randdtc OR x.exstdtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec004d AS
SELECT 'EC004d'::text AS check_id, a.usubjid, 'AE start date before consent date'::text AS detail
FROM f09_adverse_events a JOIN f01_demographics d ON d.usubjid = a.usubjid WHERE a.aestdtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec004e AS
SELECT 'EC004e'::text AS check_id, c.usubjid, 'Recurrence assessment date before consent date'::text AS detail
FROM f11_recurrence_assessment_ct c JOIN f01_demographics d ON d.usubjid = c.usubjid WHERE c.rcdtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec004f AS
SELECT 'EC004f'::text AS check_id, i.usubjid, 'Eligibility assessment date before consent date'::text AS detail
FROM f02_inclusion_exclusion i JOIN f01_demographics d ON d.usubjid = i.usubjid WHERE i.iedtc < d.rficdtc;

CREATE OR REPLACE VIEW chk_ec005 AS
SELECT 'EC005'::text AS check_id, usubjid, 'Randomization before surgery or consent'::text AS detail
FROM v_subject WHERE randdtc < prdtc OR randdtc < rficdtc;

CREATE OR REPLACE VIEW chk_ec006 AS
SELECT 'EC006'::text AS check_id, usubjid, 'Randomization more than 56 days after surgery'::text AS detail
FROM v_subject WHERE randdtc - prdtc > 56;

CREATE OR REPLACE VIEW chk_ec007 AS
SELECT 'EC007'::text AS check_id, c.usubjid, 'Recurrence dated before randomization'::text AS detail
FROM f11_recurrence_assessment_ct c JOIN f05_randomization r ON r.usubjid = c.usubjid WHERE c.rcrecdt < r.randdtc;

CREATE OR REPLACE VIEW chk_ec008 AS
SELECT 'EC008'::text AS check_id, s.usubjid, 'Study drug recorded for an observation-arm patient'::text AS detail
FROM v_subject s
WHERE s.arm LIKE 'Arm B%' AND EXISTS (SELECT 1 FROM f08_study_drug_exposure x WHERE x.usubjid = s.usubjid);

CREATE OR REPLACE VIEW chk_ec009 AS
SELECT 'EC009'::text AS check_id, s.usubjid, 'No study drug recorded for a chemotherapy-arm patient'::text AS detail
FROM v_subject s
WHERE s.arm LIKE 'Arm A%' AND NOT EXISTS (SELECT 1 FROM f08_study_drug_exposure x WHERE x.usubjid = s.usubjid);

CREATE OR REPLACE VIEW chk_ec010 AS
SELECT 'EC010'::text AS check_id, x.usubjid, 'Cycle starts after the date of last dose'::text AS detail
FROM f08_study_drug_exposure x JOIN f12_end_of_study_survival e ON e.usubjid = x.usubjid
WHERE x.exdays > 0 AND COALESCE(x.exmod, 'None') <> 'Omitted' AND x.exstdtc > e.dslstdtc;

CREATE OR REPLACE VIEW chk_ec011 AS
SELECT 'EC011'::text AS check_id, t.usubjid, (t.src || ' dated after death date')::text AS detail
FROM (SELECT usubjid, 'F06 visit' AS src, vsdtc AS dt FROM f06_vital_signs_ecog
      UNION ALL SELECT usubjid, 'F07 lab', lbdtc FROM f07_safety_labs_cea
      UNION ALL SELECT usubjid, 'F08 cycle', exstdtc FROM f08_study_drug_exposure
      UNION ALL SELECT usubjid, 'F09 AE start', aestdtc FROM f09_adverse_events
      UNION ALL SELECT usubjid, 'F10 medication start', cmstdtc FROM f10_concomitant_medications
      UNION ALL SELECT usubjid, 'F11 assessment', rcdtc FROM f11_recurrence_assessment_ct) t
JOIN f12_end_of_study_survival e ON e.usubjid = t.usubjid
WHERE e.dthdtc IS NOT NULL AND t.dt > e.dthdtc;

CREATE OR REPLACE VIEW chk_ec012 AS
SELECT 'EC012'::text AS check_id, s.usubjid, 'Stratum is not High-risk but a high-risk feature is present'::text AS detail
FROM v_subject s JOIN f03_baseline_cancer m ON m.usubjid = s.usubjid
WHERE (COALESCE(m.mht4fl,'') = 'Yes' OR COALESCE(m.mhgradfl,'') = 'Yes' OR COALESCE(m.mhvnsvfl,'') = 'Yes'
       OR COALESCE(m.mhlympfl,'') = 'Yes' OR COALESCE(m.mhprnfl,'') = 'Yes' OR COALESCE(m.mhobstfl,'') = 'Yes'
       OR COALESCE(m.mhperffl,'') = 'Yes' OR s.prlnum < 12)
  AND COALESCE(s.randstrat,'') <> 'High-risk';

CREATE OR REPLACE VIEW chk_ec013 AS
SELECT 'EC013'::text AS check_id, usubjid, 'T4 = Yes but substage IIA'::text AS detail
FROM f03_baseline_cancer WHERE mht4fl = 'Yes' AND mhstage = 'IIA';

CREATE OR REPLACE VIEW chk_ec014 AS
SELECT 'EC014'::text AS check_id, usubjid, 'Positive lymph nodes recorded in a Stage II patient'::text AS detail
FROM f04_surgery_pathology WHERE prlnpos >= 1;

CREATE OR REPLACE VIEW chk_ec015 AS
SELECT 'EC015'::text AS check_id, r.usubjid, 'Randomized but eligibility criteria not met'::text AS detail
FROM f05_randomization r JOIN f02_inclusion_exclusion i ON i.usubjid = r.usubjid
WHERE COALESCE(i.ieinc01,'') <> 'Yes' OR COALESCE(i.ieinc02,'') <> 'Yes' OR COALESCE(i.ieinc03,'') <> 'Yes'
   OR COALESCE(i.ieinc04,'') <> 'Yes' OR COALESCE(i.ieinc05,'') <> 'Yes' OR COALESCE(i.ieinc06,'') <> 'Yes'
   OR COALESCE(i.ieexc01,'') <> 'No' OR COALESCE(i.ieexc02,'') <> 'No' OR COALESCE(i.ieexc03,'') <> 'No'
   OR COALESCE(i.ieexc04,'') <> 'No' OR COALESCE(i.ieexc05,'') NOT IN ('No', 'Not applicable (male)');

CREATE OR REPLACE VIEW chk_ec016 AS
SELECT 'EC016'::text AS check_id, usubjid, 'Younger than 18 at consent'::text AS detail
FROM f01_demographics WHERE brthdtc > rficdtc - INTERVAL '18 years';

CREATE OR REPLACE VIEW chk_ec017 AS
SELECT 'EC017'::text AS check_id, usubjid, 'Recurrence = Yes but date, site or method missing'::text AS detail
FROM f11_recurrence_assessment_ct
WHERE rcyn = 'Yes' AND (rcrecdt IS NULL OR COALESCE(rcsite,'') = '' OR COALESCE(rcmeth,'') = '');

CREATE OR REPLACE VIEW chk_ec018 AS
SELECT 'EC018'::text AS check_id, usubjid, 'ECOG outside 0-5, or not 0-1 at screening'::text AS detail
FROM f06_vital_signs_ecog
WHERE CAST(ecog AS integer) NOT BETWEEN 0 AND 5
   OR (visit = 'Screening' AND CAST(ecog AS integer) NOT IN (0, 1));

CREATE OR REPLACE VIEW chk_ec019 AS
SELECT 'EC019'::text AS check_id, usubjid, 'Lab result or unit missing and test not marked not done'::text AS detail
FROM f07_safety_labs_cea
WHERE NOT COALESCE(lbstat, false) AND (lborres IS NULL OR lborresu IS NULL);

CREATE OR REPLACE VIEW chk_ec020 AS
SELECT 'EC020'::text AS check_id, usubjid, 'Vital sign outside allowed range'::text AS detail
FROM f06_vital_signs_ecog
WHERE sysbp NOT BETWEEN 60 AND 250 OR diabp NOT BETWEEN 30 AND 150 OR hr NOT BETWEEN 30 AND 200
   OR temp NOT BETWEEN 34 AND 42 OR weight NOT BETWEEN 30 AND 200;

CREATE OR REPLACE VIEW chk_ec021 AS
SELECT 'EC021'::text AS check_id, p.usubjid, 'R1 margin but recorded as completely removed'::text AS detail
FROM f04_surgery_pathology p JOIN f02_inclusion_exclusion i ON i.usubjid = p.usubjid
WHERE p.prmarg = 'R1' AND i.ieinc03 = 'Yes';

CREATE OR REPLACE VIEW chk_ec022 AS
SELECT 'EC022'::text AS check_id, usubjid, 'Dose modification details missing'::text AS detail
FROM f08_study_drug_exposure
WHERE (exmod = 'Reduced' AND exredose IS NULL)
   OR (exmod = 'Delayed' AND exdelay IS NULL)
   OR (exmod = 'Delayed and reduced' AND (exredose IS NULL OR exdelay IS NULL));

CREATE OR REPLACE VIEW chk_ec023 AS
SELECT 'EC023'::text AS check_id, usubjid, 'Early discontinuation without a reason'::text AS detail
FROM f12_end_of_study_survival
WHERE dsdecod IS NOT NULL AND dsdecod NOT IN ('Completed 24 months', 'Death') AND COALESCE(dsreas,'') = '';

CREATE OR REPLACE VIEW chk_ec024 AS
SELECT 'EC024'::text AS check_id, a.usubjid, 'AE starts before randomization'::text AS detail
FROM f09_adverse_events a JOIN f05_randomization r ON r.usubjid = a.usubjid WHERE a.aestdtc < r.randdtc;

CREATE OR REPLACE VIEW chk_ec025 AS
SELECT 'EC025'::text AS check_id, x.usubjid, 'Cycle number or days taken out of range, or cycle repeated'::text AS detail
FROM f08_study_drug_exposure x
WHERE x.excycle NOT BETWEEN 1 AND 8 OR x.exdays NOT BETWEEN 0 AND 14
   OR (SELECT COUNT(*) FROM f08_study_drug_exposure y WHERE y.usubjid = x.usubjid AND y.excycle = x.excycle) > 1;

CREATE OR REPLACE VIEW chk_ec026 AS
SELECT 'EC026'::text AS check_id, ev.usubjid, ('CT scan missing at ' || ev.visit)::text AS detail
FROM v_expected_visit ev
WHERE ev.visit IN ('Screening', 'Month 6', 'Month 12', 'Month 18', 'Month 24')
  AND NOT EXISTS (SELECT 1 FROM f11_recurrence_assessment_ct c
                  WHERE c.usubjid = ev.usubjid AND c.visit = ev.visit AND c.rcct = 'Yes');

CREATE OR REPLACE VIEW chk_ec027 AS
SELECT 'EC027'::text AS check_id, usubjid, 'Positive nodes exceed nodes examined'::text AS detail
FROM f04_surgery_pathology WHERE prlnpos > prlnum;

CREATE OR REPLACE VIEW chk_ec028 AS
SELECT 'EC028'::text AS check_id, usubjid, 'T4 = No but substage is IIB or IIC'::text AS detail
FROM f03_baseline_cancer WHERE mht4fl = 'No' AND mhstage <> 'IIA';

CREATE OR REPLACE VIEW chk_ec029 AS
SELECT 'EC029'::text AS check_id, m.usubjid, 'High-risk feature Unknown or Not evaluated while stratum is Not high-risk'::text AS detail
FROM f03_baseline_cancer m JOIN f05_randomization r ON r.usubjid = m.usubjid
WHERE r.randstrat = 'Not high-risk'
  AND (m.mht4fl IN ('Unknown', 'Not evaluated') OR m.mhgradfl IN ('Unknown', 'Not evaluated')
       OR m.mhvnsvfl IN ('Unknown', 'Not evaluated') OR m.mhlympfl IN ('Unknown', 'Not evaluated')
       OR m.mhprnfl IN ('Unknown', 'Not evaluated') OR m.mhobstfl IN ('Unknown', 'Not evaluated')
       OR m.mhperffl IN ('Unknown', 'Not evaluated'));

CREATE OR REPLACE VIEW chk_ec030 AS
SELECT 'EC030'::text AS check_id, m.usubjid, 'Diagnosis, surgery or pathology dates out of order'::text AS detail
FROM f03_baseline_cancer m JOIN f04_surgery_pathology p ON p.usubjid = m.usubjid
WHERE m.mhdtc > p.prdtc OR p.prpathdtc < p.prdtc;

CREATE OR REPLACE VIEW chk_ec031 AS
SELECT 'EC031'::text AS check_id, usubjid, 'Diastolic BP not lower than systolic'::text AS detail
FROM f06_vital_signs_ecog WHERE diabp >= sysbp;

CREATE OR REPLACE VIEW chk_ec032 AS
SELECT 'EC032'::text AS check_id, usubjid, 'Vital sign value missing and not marked not done'::text AS detail
FROM f06_vital_signs_ecog
WHERE NOT COALESCE(vsstat, false)
  AND (sysbp IS NULL OR diabp IS NULL OR hr IS NULL OR temp IS NULL OR weight IS NULL);

CREATE OR REPLACE VIEW chk_ec033 AS
SELECT 'EC033'::text AS check_id, usubjid, 'Lab unit does not match the test, or reference high is below low'::text AS detail
FROM f07_safety_labs_cea
WHERE (lborresu IS NOT NULL AND lborresu <>
         CASE lbtest WHEN 'Hemoglobin' THEN 'g/dL' WHEN 'ANC' THEN '10^9/L' WHEN 'Platelets' THEN '10^9/L'
                     WHEN 'Creatinine' THEN 'umol/L' WHEN 'Total bilirubin' THEN 'umol/L'
                     WHEN 'ALT' THEN 'U/L' WHEN 'AST' THEN 'U/L' WHEN 'CEA' THEN 'ng/mL' END)
   OR (lbnrlo IS NOT NULL AND lbnrhi IS NOT NULL AND lbnrhi < lbnrlo);

CREATE OR REPLACE VIEW chk_ec034 AS
SELECT 'EC034'::text AS check_id, usubjid, 'Dose modification status, doses, days or details do not agree'::text AS detail
FROM f08_study_drug_exposure
WHERE (exmod = 'Omitted' AND (COALESCE(exdose, -1) <> 0 OR COALESCE(exdays, -1) <> 0))
   OR (exdose < expldose AND COALESCE(exmod, 'None') NOT IN ('Reduced', 'Delayed', 'Delayed and reduced', 'Omitted'))
   OR (exmod = 'Reduced' AND exredose IS NULL)
   OR (exmod = 'Delayed' AND exdelay IS NULL)
   OR (exmod = 'Delayed and reduced' AND (exredose IS NULL OR exdelay IS NULL));

CREATE OR REPLACE VIEW chk_ec035 AS
SELECT 'EC035'::text AS check_id, x.usubjid, 'Cycle 1 does not start on the randomization date'::text AS detail
FROM f08_study_drug_exposure x JOIN f05_randomization r ON r.usubjid = x.usubjid
WHERE x.excycle = 1 AND x.exstdtc <> r.randdtc;

CREATE OR REPLACE VIEW chk_ec036 AS
SELECT 'EC036'::text AS check_id, a.usubjid, 'Not applicable (observation arm) used for an Arm A patient'::text AS detail
FROM f09_adverse_events a JOIN f05_randomization r ON r.usubjid = a.usubjid
WHERE r.arm LIKE 'Arm A%'
  AND (a.aerel = 'Not applicable (observation arm)' OR a.aeacn = 'Not applicable (observation arm)');

CREATE OR REPLACE VIEW chk_ec037 AS
SELECT 'EC037'::text AS check_id, a.usubjid, 'AE action has no matching dose modification on F08'::text AS detail
FROM f09_adverse_events a
WHERE a.aeacn IN ('Dose reduced', 'Delayed')
  AND NOT EXISTS (SELECT 1 FROM f08_study_drug_exposure x
                  WHERE x.usubjid = a.usubjid AND x.exmod IN ('Reduced', 'Delayed', 'Delayed and reduced'));

CREATE OR REPLACE VIEW chk_ec038 AS
SELECT 'EC038'::text AS check_id, usubjid, 'AE ongoing status and end date do not agree'::text AS detail
FROM f09_adverse_events
WHERE (COALESCE(aeongo, false) AND aeendtc IS NOT NULL) OR (NOT COALESCE(aeongo, false) AND aeendtc IS NULL)
UNION ALL
SELECT 'EC038'::text AS check_id, usubjid, 'Medication ongoing status and end date do not agree, or end before start'::text AS detail
FROM f10_concomitant_medications
WHERE (COALESCE(cmongo, false) AND cmendtc IS NOT NULL) OR (NOT COALESCE(cmongo, false) AND cmendtc IS NULL)
   OR cmendtc < cmstdtc;

CREATE OR REPLACE VIEW chk_ec039 AS
SELECT 'EC039'::text AS check_id, usubjid, 'Dose entered without a unit'::text AS detail
FROM f10_concomitant_medications WHERE cmdose IS NOT NULL AND COALESCE(cmdosu, '') = '';

CREATE OR REPLACE VIEW chk_ec040 AS
SELECT 'EC040'::text AS check_id, usubjid, 'CT scan date after the assessment date'::text AS detail
FROM f11_recurrence_assessment_ct WHERE rcctdtc > rcdtc;

CREATE OR REPLACE VIEW chk_ec042 AS
SELECT 'EC042'::text AS check_id, e.usubjid, 'Treatment stopped for disease recurrence but recurrence not documented as Yes in F11'::text AS detail
FROM f12_end_of_study_survival e
WHERE e.dstxrsn = 'Disease recurrence'
  AND NOT EXISTS (SELECT 1 FROM f11_recurrence_assessment_ct c WHERE c.usubjid = e.usubjid AND c.rcyn = 'Yes');

CREATE OR REPLACE VIEW chk_ec043 AS
SELECT 'EC043'::text AS check_id, usubjid, 'Survival status and death details do not agree'::text AS detail
FROM f12_end_of_study_survival
WHERE (dssurv = 'Dead' AND (dthdtc IS NULL OR dthcaus IS NULL))
   OR (dssurv IN ('Alive', 'Unknown') AND (dthdtc IS NOT NULL OR dthcaus IS NOT NULL));

CREATE OR REPLACE VIEW chk_ec044 AS
SELECT 'EC044'::text AS check_id, s.usubjid, 'Last dose date or treatment discontinuation reason does not match the arm'::text AS detail
FROM v_subject s
WHERE (s.arm LIKE 'Arm A%' AND EXISTS (SELECT 1 FROM f08_study_drug_exposure x WHERE x.usubjid = s.usubjid AND x.exdays > 0)
       AND s.dslstdtc IS NULL)
   OR (s.arm LIKE 'Arm A%'
       AND (SELECT COUNT(*) FROM f08_study_drug_exposure x WHERE x.usubjid = s.usubjid AND x.exdays > 0) BETWEEN 1 AND 7
       AND COALESCE(s.dstxrsn, '') = '')
   OR (s.arm LIKE 'Arm B%'
       AND (s.dslstdtc IS NOT NULL OR s.dstxrsn IS NOT NULL
            OR EXISTS (SELECT 1 FROM f08_study_drug_exposure x WHERE x.usubjid = s.usubjid)));

CREATE OR REPLACE VIEW chk_ec045 AS
SELECT 'EC045'::text AS check_id, usubjid, 'Histology recorded as Other'::text AS detail
FROM f03_baseline_cancer WHERE mhcell = 'Other';

CREATE OR REPLACE VIEW chk_ec046 AS
SELECT 'EC046'::text AS check_id, s.usubjid, 'Eligibility confirmed on F05 does not agree with F02'::text AS detail
FROM v_subject s JOIN f02_inclusion_exclusion i ON i.usubjid = s.usubjid
WHERE s.randelig IS NOT NULL
  AND ((s.randelig = 'Yes' AND NOT (i.ieinc01 = 'Yes' AND i.ieinc02 = 'Yes' AND i.ieinc03 = 'Yes' AND i.ieinc04 = 'Yes'
            AND i.ieinc05 = 'Yes' AND i.ieinc06 = 'Yes' AND i.ieexc01 = 'No' AND i.ieexc02 = 'No' AND i.ieexc03 = 'No'
            AND i.ieexc04 = 'No' AND i.ieexc05 IN ('No', 'Not applicable (male)')))
    OR (s.randelig = 'No' AND (i.ieinc01 = 'Yes' AND i.ieinc02 = 'Yes' AND i.ieinc03 = 'Yes' AND i.ieinc04 = 'Yes'
            AND i.ieinc05 = 'Yes' AND i.ieinc06 = 'Yes' AND i.ieexc01 = 'No' AND i.ieexc02 = 'No' AND i.ieexc03 = 'No'
            AND i.ieexc04 = 'No' AND i.ieexc05 IN ('No', 'Not applicable (male)'))));

CREATE OR REPLACE VIEW chk_ec047a AS
SELECT 'EC047a'::text AS check_id, ev.usubjid, ('Vital signs record missing at ' || ev.visit)::text AS detail
FROM v_expected_visit ev
WHERE NOT EXISTS (SELECT 1 FROM f06_vital_signs_ecog v WHERE v.usubjid = ev.usubjid AND v.visit = ev.visit);

CREATE OR REPLACE VIEW chk_ec047b AS
SELECT 'EC047b'::text AS check_id, ev.usubjid, ('Lab record missing for ' || t.lbtest || ' at ' || ev.visit)::text AS detail
FROM v_expected_visit ev
CROSS JOIN (VALUES ('Hemoglobin'), ('ANC'), ('Platelets'), ('Creatinine'), ('ALT'), ('AST'), ('Total bilirubin'), ('CEA')) AS t(lbtest)
WHERE NOT EXISTS (SELECT 1 FROM f07_safety_labs_cea l
                  WHERE l.usubjid = ev.usubjid AND l.visit = ev.visit AND l.lbtest = t.lbtest);

CREATE OR REPLACE VIEW chk_ec048 AS
SELECT 'EC048'::text AS check_id, usubjid, 'Date of last dose after study end date'::text AS detail
FROM f12_end_of_study_survival WHERE dslstdtc > dsstdtc;

CREATE OR REPLACE VIEW chk_ec049 AS
SELECT 'EC049'::text AS check_id, e.usubjid, 'Death date before randomization'::text AS detail
FROM f12_end_of_study_survival e JOIN f05_randomization r ON r.usubjid = e.usubjid WHERE e.dthdtc < r.randdtc;

CREATE OR REPLACE VIEW chk_ec050 AS
SELECT 'EC050'::text AS check_id, usubjid, 'CT scan done but CT scan date missing'::text AS detail
FROM f11_recurrence_assessment_ct WHERE rcct = 'Yes' AND rcctdtc IS NULL;

CREATE OR REPLACE VIEW chk_ec051 AS
SELECT 'EC051'::text AS check_id, ev.usubjid, ('Recurrence assessment missing at ' || ev.visit)::text AS detail
FROM v_expected_visit ev
WHERE ev.visit IN ('Month 6', 'Month 12', 'Month 18', 'Month 24')
  AND NOT EXISTS (SELECT 1 FROM f11_recurrence_assessment_ct c
                  WHERE c.usubjid = ev.usubjid AND c.visit = ev.visit AND c.rcyn IS NOT NULL);

CREATE OR REPLACE VIEW chk_ec052 AS
SELECT 'EC052'::text AS check_id, usubjid, 'Dose modified but reason missing'::text AS detail
FROM f08_study_drug_exposure
WHERE exmod IS NOT NULL AND exmod <> 'None' AND COALESCE(exreas, '') = '';

CREATE OR REPLACE VIEW chk_ec053 AS
SELECT 'EC053'::text AS check_id, e.usubjid, 'Study end, last contact or death date inconsistent'::text AS detail
FROM f12_end_of_study_survival e JOIN f05_randomization r ON r.usubjid = e.usubjid
WHERE e.dsstdtc < r.randdtc
   OR (e.dslcdtc IS NOT NULL AND e.dslcdtc > e.dsstdtc)
   OR (e.dthdtc IS NOT NULL AND e.dthdtc > e.dsstdtc);

-- ---------- all discrepancies ----------
CREATE OR REPLACE VIEW all_discrepancies AS
SELECT * FROM chk_ec001 UNION ALL SELECT * FROM chk_ec002 UNION ALL SELECT * FROM chk_ec003
UNION ALL SELECT * FROM chk_ec004a UNION ALL SELECT * FROM chk_ec004b UNION ALL SELECT * FROM chk_ec004c
UNION ALL SELECT * FROM chk_ec004d UNION ALL SELECT * FROM chk_ec004e UNION ALL SELECT * FROM chk_ec004f
UNION ALL SELECT * FROM chk_ec005 UNION ALL SELECT * FROM chk_ec006 UNION ALL SELECT * FROM chk_ec007
UNION ALL SELECT * FROM chk_ec008 UNION ALL SELECT * FROM chk_ec009 UNION ALL SELECT * FROM chk_ec010
UNION ALL SELECT * FROM chk_ec011 UNION ALL SELECT * FROM chk_ec012 UNION ALL SELECT * FROM chk_ec013
UNION ALL SELECT * FROM chk_ec014 UNION ALL SELECT * FROM chk_ec015 UNION ALL SELECT * FROM chk_ec016
UNION ALL SELECT * FROM chk_ec017 UNION ALL SELECT * FROM chk_ec018 UNION ALL SELECT * FROM chk_ec019
UNION ALL SELECT * FROM chk_ec020 UNION ALL SELECT * FROM chk_ec021 UNION ALL SELECT * FROM chk_ec022
UNION ALL SELECT * FROM chk_ec023 UNION ALL SELECT * FROM chk_ec024 UNION ALL SELECT * FROM chk_ec025
UNION ALL SELECT * FROM chk_ec026 UNION ALL SELECT * FROM chk_ec027 UNION ALL SELECT * FROM chk_ec028
UNION ALL SELECT * FROM chk_ec029 UNION ALL SELECT * FROM chk_ec030 UNION ALL SELECT * FROM chk_ec031
UNION ALL SELECT * FROM chk_ec032 UNION ALL SELECT * FROM chk_ec033 UNION ALL SELECT * FROM chk_ec034
UNION ALL SELECT * FROM chk_ec035 UNION ALL SELECT * FROM chk_ec036 UNION ALL SELECT * FROM chk_ec037
UNION ALL SELECT * FROM chk_ec038 UNION ALL SELECT * FROM chk_ec039 UNION ALL SELECT * FROM chk_ec040
UNION ALL SELECT * FROM chk_ec042 UNION ALL SELECT * FROM chk_ec043 UNION ALL SELECT * FROM chk_ec044
UNION ALL SELECT * FROM chk_ec045 UNION ALL SELECT * FROM chk_ec046 UNION ALL SELECT * FROM chk_ec047a
UNION ALL SELECT * FROM chk_ec047b UNION ALL SELECT * FROM chk_ec048 UNION ALL SELECT * FROM chk_ec049
UNION ALL SELECT * FROM chk_ec050 UNION ALL SELECT * FROM chk_ec051 UNION ALL SELECT * FROM chk_ec052
UNION ALL SELECT * FROM chk_ec053;
