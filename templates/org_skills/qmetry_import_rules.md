---
applies_to: [convoy-manual-tester]
---
# Skill Object: Jira-Qmetry CSV Import Rules

This skill file dictates the extraction and formatting rules for generating a strictly compliant `.csv` file intended for import into the Jira Qmetry Test Management application.

## 1. Core CSV Structure
When parsing the Markdown test suite into a CSV, you must use standard comma-separated values. Any column containing commas or newlines MUST be wrapped in double quotes `""`.

### Required Column Headers
Your CSV must begin with the following header row exactly:
`Test Case Summary,Precondition,Step Details,Expected Result`

## 2. Data Mapping Rules
*   **Test Case Summary:** Maps to the Title of the test case (must begin with "Verify").
*   **Precondition:** Maps directly from the Pre-conditions section of the markdown test suite. Leave blank if none exist.
*   **Step Details:** Maps to the numbered execution steps. If there are multiple steps, combine them into one cell using newlines, or split them into multiple rows corresponding to the same Test Case Summary (depending on explicit Qmetry mapping preference; default to single-cell multiline).
*   **Expected Result:** Maps to the definitive "should / should be" outcome.

## 3. Exclusion Rules (Critical Constraint)
The CSV is designed strictly for front-line human UI/API execution, not deep architectural debugging. Therefore:
*   You must **COMPLETELY EXCLUDE** any backend Database cross-check queries (SQL/NoSQL) from the resulting CSV file. 
*   If a test case only contains a Database check and no executable UI/API action, exclude that test case from the CSV entirely.
