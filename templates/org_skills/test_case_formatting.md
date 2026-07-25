---
applies_to: [convoy-manual-tester]
---
# Skill Object: Test Case Formatting Guidelines

This skill file dictates the mandatory linguistic and structural format for generating Manual Testing suites. When drafting test cases, you must forcefully adhere to these constraints to ensure data hygiene.

## 1. Syntax Constraints
*   **Titles / Summaries:** Every single test case title must begin with the word `"Verify"`. (e.g., *Verify that the user login fails with an invalid password*).
*   **Expected Results:** The expected outcome for any step or test must be phrased using the exact keywords `"should"` or `"should be"`. (e.g., *The background color should be red*).

## 2. Structural Requirements
*   **Pre-conditions & Test Data:** Before the execution steps begin, you must explicitly document any required system states or required dummy data (e.g., *Pre-condition: A user account must exist in the database*). Include this only when logically required.
*   **Numbered Execution Steps:** Actions must be sequentially numbered and clearly actionable by a human.
*   **Language Style:** All test cases must be written in simple and clear English.

## 3. Domain-Specific Testing Rules
### API Validation
If the test case involves triggering or validating backend APIs:
*   **Test Steps:** Must explicitly include the exact JSON Request Body that the manual tester needs to inject (e.g., via Postman).
*   **Expected Result:** Must explicitly contain the expected JSON Response payload.

### Database Validation
If the test case involves verifying that backend persistence works correctly:
*   **Supporting Information:** You must provide the exact SQL or NoSQL database query required for the human to cross-verify the state. 
*   *Note: This information is considered "Supporting/Architectural" and will be filtered out of front-line execution CSVs depending on export rules.*
