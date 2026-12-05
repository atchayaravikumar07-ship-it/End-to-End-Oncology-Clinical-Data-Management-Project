# End-to-End Clinical Data Management Project: Stage II Colon Cancer Trial (Simulated Study)

**Prepared by:** Atchaya R | **Date:** November 2026

> Simulated study for training purposes. No real patient data.

## Summary

COLO-ADJ-001 is a simulated randomized, open-label, Phase II study of **adjuvant capecitabine versus observation after surgery in stage II colon cancer**. Sixty patients are randomized 1:1, and the primary endpoint is disease-free survival at 24 months.

This project follows the data management work for that study from protocol to database lock: reading the protocol, designing the CRF, writing and testing edit checks, entering and loading data, finding discrepancies with SQL, managing queries, reconciling laboratory data, and locking the database.

The protocol was written by the author, using a published systematic review of adjuvant therapy in stage II colon cancer as the starting question. In a real study the sponsor and clinical team write the protocol and Clinical Data Management works from it.

## Results at a glance

| Area | Result |
|---|---|
| Study population | 66 screened, 60 randomized (30 per arm), 6 screen failures |
| CRF | 12 eCRF forms, built from the protocol Schedule of Assessments |
| Edit checks | 58 active (59 including one retired): 33 cross-form, 22 cross-field, 3 single-field; 41 errors and 17 warnings |
| UAT Part 1 (Excel entry rules) | 52 tests: dropdowns, ranges, dates, Subject ID, Yes/No fields, required fields |
| UAT Part 2 (SQL checks) | 73 planted-error scenarios plus 2 clean control subjects, covering all 58 active checks |
| Simulated data | 54 planted errors in 35 subjects; the SQL checks found 59 check-subject discrepancies |
| Lab reconciliation | 11 differences found; 0 after corrections |
| Query log | 70 queries (59 from edit checks, 11 from reconciliation); all closed: 68 data corrected, 2 confirmed as protocol deviations |
| Audit trail | 80 entries, each linked to a query ID and a reason |
| Database lock | 14-item checklist and lock statement |

## If you have five minutes

1. Study protocol and study documents (`Study_Documents`)
2. Edit check specification and UAT testing (`UAT_and_SQL_Checks`)
3. Query log (`Query_Management`)
4. Data corrections and audit trail (`Data_Correction_and_Audit_Trail`)
5. Summary report and database lock checklist (`Reports_and_Database_Lock`)

## Repository contents

**Study_Documents/**
- Study Protocol v1.1 (Word and PDF)
- CRF Design Workbook (12 forms)
- CDASH Mapping Specification
- Data Management Plan

**Data_Entry_and_Validation/**
- Data Entry Workbook with validation rules

**UAT_and_SQL_Checks/**
- Table creation SQL script
- SQL edit checks
- UAT Part 2 test data
- Edit Check Specification
- UAT Part 1 Excel test file
- UAT Part 2 Excel test file

**Simulated_Data/**
- Simulated study data CSV files

**Query_Management/**
- Query Log

**Lab_Reconciliation/**
- Central laboratory reconciliation SQL script
- Lab Reconciliation workbook

**Data_Correction_and_Audit_Trail/**
- Data correction SQL script
- Audit Trail workbook

**Reports_and_Database_Lock/**
- Summary Report
- Database Lock Checklist
- Final lock documentation

**Screenshots_and_Evidence/**
- Screenshots and evidence of validation, UAT, SQL checks, query review, data corrections and reconciliation

**Final_Archive_Files_ReadOnly/**
- Archived simulated data CSV files
- Archived Audit Trail workbook

## Workflow

| Step | What was produced |
|---|---|
| 1. Protocol review | Protocol v1.1 with Schedule of Assessments and data to be collected |
| 2. CRF/eCRF design | 12 forms with fields, data types, allowed values, required rules |
| 3. CDASH mapping | CDASH variable, mapping status and basis for each field |
| 4. Edit check specification | 58 active checks with IDs, types, severity and messages |
| 5. Data Management Plan | Roles, data flow, checks, queries, reconciliation, lock (ACDM structure) |
| 6. Build and UAT | Excel data entry workbook with validation rules, PostgreSQL tables, UAT Parts 1 and 2 |
| 7. Data entry | Simulated data for 66 subjects with planted errors |
| 8. Query management | Query log with status, response and resolution |
| 9. Cleaning and reconciliation | SQL checks, lab file reconciliation, corrections with an audit trail |
| 10. Database lock | Summary report, lock checklist and lock statement |

### How the pieces fit

```
Excel eCRF (entry rules)  ->  CSV export  ->  PostgreSQL tables  ->  SQL checks
        |                                                              |
   UAT Part 1                                                    UAT Part 2
                                  Query log  <-  discrepancies  <-  lab reconciliation
                                      |
                           corrections + audit trail  ->  re-run checks  ->  lock
```

Simple rules run in Excel while data is typed. Rules that compare fields or forms (for example, randomization before surgery) run as SQL checks in PostgreSQL. This mirrors the split between EDC checks and programmed checks in a real study.

## Scope and simplifications

- **Medical coding** (MedDRA, WHODrug) is described in the protocol but was not performed. Verbatim terms are kept.
- **Annotated eCRF** is simplified: the SDTM domain of each form is listed in the form list, and field-level SDTM annotation was not done.
- **CDASH mapping** was checked against CDASHIG v2.3 and the CDASH Model v1.3. "Matches" refers to the variable name and meaning only. Allowed values were not compared with CDASH codelists. Rows that could not be confirmed are marked To verify, and vital sign test codes were not all confirmed in CDISC controlled terminology.
- **Working variable names** are used in the CRF (date variables follow the SDTM style, such as `AESTDTC`). The CDASH names are shown in the mapping file.
- **Not a real EDC.** Data entry rules run in Excel and cross-form checks run in PostgreSQL. Excel validation does not run on pasted values (shown in UAT test E052).
- **No source documents or laboratory reports exist.** All site responses, laboratory communications and corrections in the query log are simulated.
- **SAE reconciliation** was not performed because no safety database is simulated.
- - **Some CDASH highly recommended items are not collected as separate fields:** the medical condition term and disposition category.
-- -- **Eligibility data:** F02 records each individual inclusion and exclusion criterion as Yes/No, while F05 records the overall eligibility confirmation (RANDELIG) as Yes/No.
- Allowed ranges and thresholds are working design values for this study, and not all are protocol-defined.
- Dates are full dates only, and the time of vital signs is not collected.
- Capecitabine doses in the simulated data are illustrative and are not clinical guidance.
- No calendar timelines apply, and one person holds all roles.

## Design decisions

| Decision | Detail |
|---|---|
| Subject IDs | COLO-ADJ-001-001 to COLO-ADJ-001-080, system-assigned. The range leaves room for screen failures; 66 IDs were used |
| Staging | AJCC 8th Edition, as explicitly specified in the study protocol (Section 7 – Data to be collected). |
| Weight and BSA | Weight is collected once per visit (F06); height once (F01). BSA for dosing uses the weight at Randomization / Cycle 1 Day 1 |
| Recurrence and follow-up | Disease recurrence and treatment discontinuation do not end study follow-up. The treatment discontinuation reason is recorded separately from the follow-up status |
| Seriousness | Six Yes/No items (death, hospitalization, life-threatening, disability, congenital anomaly, other medically important) |
| Lab reconciliation | The central lab file is the reference, so the CRF is corrected to match it |
| Query resolutions | Data corrected when a record changes; Confirmed correct when nothing changes (for example, a documented protocol deviation) |

## How to reproduce

You need PostgreSQL, pgAdmin and Excel.

1. Create an empty database named `colo_adj_001`.
2. Run `COLO-ADJ-001_create_tables.sql` to create the 12 tables.
3. Unzip `COLO-ADJ-001_Simulated_Data_CSV.zip` and load the 12 table CSV files (use `COLO-ADJ-001_load_data_template.sql` or pgAdmin Import/Export).
4. Run `SET search_path TO public;` and then `COLO-ADJ-001_sql_checks.sql`. Then run:
   ```sql
   SELECT DISTINCT check_id, usubjid FROM all_discrepancies ORDER BY 1, 2;
   ```
   You should see 59 rows.
5. Create `central_lab_file`, load the lab CSV and run `COLO-ADJ-001_lab_reconciliation.sql`. `lab_reconciliation` should return 11 rows.
6. Work through the query log.
7. Run `COLO-ADJ-001_corrections_with_audit_trail.sql` once. Two discrepancies remain (EC006 and EC015, confirmed as protocol deviations) and the reconciliation returns no rows.
8. To repeat UAT Part 2, run `COLO-ADJ-001_uat_part2_test_data.sql`, then `SET search_path TO uat;` and the checks script.

## Standards and tools

Microsoft Excel, PostgreSQL and pgAdmin, Microsoft Word, the CDISC Library (CDASHIG v2.3, CDASH Model v1.3), the ACDM Data Management Plan template, CTCAE v5.0 and AJCC 8th edition.

## Skills shown

Protocol review, CRF design, CDASH mapping, edit check specification, user acceptance testing, SQL data validation, query management, laboratory reconciliation, audit trail, data management planning and database lock.

## Versions

Protocol v1.1, Data Management Plan v1.0.

## Note on AI assistance

Claude (Anthropic) was used to assist with drafting project documents, selected SQL queries, and generating simulated study data. The study design, CDASH mapping, validation of project deliverables, execution of SQL checks, and verification of results were performed by the author. The project reflects my understanding of clinical data management workflows and my practical application of CDM concepts through independent review, testing, and verification.
