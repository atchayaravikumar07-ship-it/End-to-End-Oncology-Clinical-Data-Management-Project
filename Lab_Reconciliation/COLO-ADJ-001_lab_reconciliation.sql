-- =====================================================================
-- COLO-ADJ-001 : Laboratory reconciliation (non-CRF data)
-- Compares the simulated central laboratory file with the laboratory form (F07).
-- Records are matched on subject ID, visit and lab test. Every difference becomes a row.
--
-- HOW TO USE (pgAdmin Query Tool on colo_adj_001, search_path = public)
--   1. Create the table (first statement below).
--   2. Load central_lab_file.csv into it: right-click the table > Import/Export Data,
--      format CSV, header on, NULL string empty. (In psql you can use the \copy line below.)
--   3. Run the view, then:  SELECT * FROM lab_reconciliation ORDER BY usubjid, visit, lbtest;
--   4. Each row is one discrepancy for the query log (source = Reconciliation).
-- =====================================================================
SET search_path TO public;

CREATE TABLE IF NOT EXISTS central_lab_file (
  usubjid  text,
  visit    text,
  lbtest   text,
  lbdtc    date,
  lborres  numeric,
  lborresu text
);

-- psql only (one line):
-- \copy central_lab_file (usubjid, visit, lbtest, lbdtc, lborres, lborresu) FROM 'C:/COLO-ADJ-001/04_Data/central_lab_file.csv' WITH (FORMAT csv, HEADER true, NULL '')

CREATE OR REPLACE VIEW lab_reconciliation AS
SELECT c.usubjid, c.visit, c.lbtest, 'record missing from lab file'::text AS difference,
       ('F07 has this record; the lab file does not')::text AS detail
FROM f07_safety_labs_cea c
WHERE NOT EXISTS (SELECT 1 FROM central_lab_file l WHERE l.usubjid = c.usubjid AND l.visit = c.visit AND l.lbtest = c.lbtest)
UNION ALL
SELECT l.usubjid, l.visit, l.lbtest, 'record missing from CRF (F07)',
       ('The lab file has this record; F07 does not')
FROM central_lab_file l
WHERE NOT EXISTS (SELECT 1 FROM f07_safety_labs_cea c WHERE c.usubjid = l.usubjid AND c.visit = l.visit AND c.lbtest = l.lbtest)
UNION ALL
SELECT c.usubjid, c.visit, c.lbtest, 'collection date differs',
       ('CRF ' || COALESCE(CAST(c.lbdtc AS text), 'blank') || ', lab file ' || COALESCE(CAST(l.lbdtc AS text), 'blank'))
FROM f07_safety_labs_cea c JOIN central_lab_file l ON l.usubjid = c.usubjid AND l.visit = c.visit AND l.lbtest = c.lbtest
WHERE c.lbdtc IS DISTINCT FROM l.lbdtc
UNION ALL
SELECT c.usubjid, c.visit, c.lbtest, 'value differs',
       ('CRF ' || COALESCE(CAST(c.lborres AS text), 'blank') || ', lab file ' || COALESCE(CAST(l.lborres AS text), 'blank'))
FROM f07_safety_labs_cea c JOIN central_lab_file l ON l.usubjid = c.usubjid AND l.visit = c.visit AND l.lbtest = c.lbtest
WHERE c.lborres IS DISTINCT FROM l.lborres
UNION ALL
SELECT c.usubjid, c.visit, c.lbtest, 'unit differs',
       ('CRF ' || COALESCE(c.lborresu, 'blank') || ', lab file ' || COALESCE(l.lborresu, 'blank'))
FROM f07_safety_labs_cea c JOIN central_lab_file l ON l.usubjid = c.usubjid AND l.visit = c.visit AND l.lbtest = c.lbtest
WHERE c.lborresu IS DISTINCT FROM l.lborresu;

-- Summary by type of difference
-- SELECT difference, COUNT(*) FROM lab_reconciliation GROUP BY difference ORDER BY difference;
