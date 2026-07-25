# Skill: Registry State Determination

## Purpose
To calculate and output three execution variables (`Execution_Mode`, `Lifecycle_State` and `CR_Artifact`) based purely on the explicit state of the `00_feature_registry.md`. 

This algorithm is intended to provide agent's state variables required to decide on which execution path the agent should take based on its own SOP.

## Inputs and Outputs

### Inputs
Following **Mandatory** variables should be explicitly defined by the requesting agent before running this algorithm:
*   `Target_Persona`
    *   Your exact agent name as it appears in the registry (e.g., `01_Requirement_Analysis`)
    *   Expected to be passed when referencing this algorithm file  
*   `Upstream_Dependent`
    *   The name of the immediate upstream agent you rely on
    *   Expected to be passed when referencing this algorithm file
    *   **Note:** If there is no upstream agent, this should be set to `None`.
*   `Downstream_Dependent`
    *   The name of the immediate downstream agent that relies on you (if any)
    *   Expected to be passed when referencing this algorithm file
*   `Registry_Content`: The raw markdown content of the `00_feature_registry.md` file - Expected to read from the file itself.

### Outputs

Following are the output variables expected to be returned by the agent
*   `Execution_Mode`: Either `Mode 1`, `Mode 2`, or `Mode 3` (to be consumed by the agent SOP)
*   `Lifecycle_State`: Either `None`, `State A`, `State B`, or `State C` (to be consumed by the agent SOP)
*   `CR_Artifact`: The name of the active change request artifact (e.g., `00_change_request_[ID].md`) - Only applicable when `Execution_Mode == Mode 2`
*   `Defect_Artifact`: The name of the active defect report artifact (e.g., `06_defect_report_[ID].md`) - Only applicable when `Execution_Mode == Mode 3`

## Step 1: Initial Guardrails
Evaluate the checkbox of your `Upstream_Dependent` under `## Pipeline Status (V1 Build)` section of `Registry_Content`. 
*   **Condition A:** **IF** `Upstream_Dependent` is `[x]` (Checked) OR if `Upstream_Dependent == None`
    *   Continue to **Step 2: Determine `Execution_Mode`**
*   **Condition B:** **IF** the above **Condition A** is not met
    *   Set `Execution_Mode = None`
    *   Set `Lifecycle_State = None`
    *   Set `CR_Artifact = None`
    *   Continue to **Step 5: Return Outputs**.


## Step 2: Determine `Execution_Mode`
Scan the `Registry_Content` for checkboxes `[ ]` assigned to your `Target_Persona`.
*   **Condition A:** **IF** you have a `[ ] (PENDING)` box under any `### 06_defect_report_[ID].md` sections inside `## Active Defects`
    *   Set `Execution_Mode = Mode 3 (Defect)`
    *   Set `Defect_Artifact = 06_defect_report_[ID].md`
        *   The ID should be the ID of the defect in which you have a `[ ] (PENDING)` box.
        *   **IF** multiple defect sections contain `[ ] (PENDING)` for your `Target_Persona`, select the one with the **lowest numerical ID**.
    *   Continue to **Step 5: Return Outputs**. (Defects bypass Lifecycle States and Secondary Guardrails as they are isolated loops).
*   **Condition B:** **IF** your checkbox under `## Pipeline Status (V1 Build)` is `[ ]` **AND** you have **NO** `[ ] (PENDING)` boxes under any `### 00_change_request_[ID].md` sections inside `## Change Requests`
    *   Set `Execution_Mode = Mode 1 (Standard Build)`
    *   Set `Lifecycle_State = None`
    *   Set `CR_Artifact = None`
    *   Set `Defect_Artifact = None`
    *   Continue to **Step 5: Return Outputs**
*   **Condition C:** **IF** you have a `[ ] (PENDING)` box under any `### 00_change_request_[ID].md` sections inside `## Change Requests`
    *   Set `Execution_Mode = Mode 2 (Scope Creep)`
    *   Set `CR_Artifact = 00_change_request_[ID].md`
        *   The ID should be the ID of the change request in which you have a `[ ] (PENDING)` box.
        *   **IF** multiple CR sections contain `[ ] (PENDING)` for your `Target_Persona`, select the one with the **lowest numerical ID**.
    *   Continue to **Step 3: Secondary Guardrail**.
*   **Condition D:** **IF** none of the above conditions (A, B, or C) are met
    *   Set `Execution_Mode = None`
    *   Set `Lifecycle_State = None`
    *   Set `CR_Artifact = None`
    *   Set `Defect_Artifact = None`
    *   Continue to **Step 5: Return Outputs**.

## Step 3: Secondary Guardrail
Evaluate the checkbox of your `Upstream_Dependent` under the `### 00_change_request_[ID].md` section, corresponding to your `CR_Artifact`, inside `## Change Requests` block of the `Registry_Content`.
*   **Condition A:** **IF** `Upstream_Dependent` is `[x]` (OR if `Upstream_Dependent == None`).
    *   Continue to **Step 4: Determine `Lifecycle_State`**.
*   **Condition B:** **IF** the above **Condition A** is not met
    *   Set `Execution_Mode = None`
    *   Set `Lifecycle_State = None`
    *   Set `CR_Artifact = None`
    *   Continue to **Step 5: Return Outputs**.

## Step 4: Determine `Lifecycle_State`
If cleared by the **Step 3: Secondary Guardrail**, determine the `Lifecycle_State` by looking strictly at the `## Pipeline Status (V1 Build)` section of `Registry_Content`.
*   **Condition A:** IF your `Target_Persona` V1 checkbox is `[ ]`.
    *   Set `Lifecycle_State = State A (Pre-Execution)`.
    *   Continue to **Step 5: Return Outputs**
*   **Condition B:** IF your `Target_Persona` V1 checkbox is `[x]`, AND your `Downstream_Dependent` V1 checkbox is `[ ]`.
    *   Set `Lifecycle_State = State B (Intermediate Stalled)`.
    *   Continue to **Step 5: Return Outputs**
*   **Condition C:** IF your `Target_Persona` V1 checkbox is `[x]`, AND your `Downstream_Dependent` V1 checkbox is `[x]` OR if `Downstream_Dependent == None`.
    *   Set `Lifecycle_State = State C (True Scope Creep)`.
    *   Continue to **Step 5: Return Outputs**
*   **Condition D:** **IF** none of the above 3 Conditions (A, B & C) are met
    *   Set `Execution_Mode = None`
    *   Set `Lifecycle_State = None`
    *   Set `CR_Artifact = None`
    *   Continue to **Step 5: Return Outputs**.

## Step 5: Return Outputs
Upon successful completion of the above steps, return the following four outputs for use by the calling agent's SOP:
1.  **`Execution_Mode`**
2.  **`Lifecycle_State`**
3.  **`CR_Artifact`**
4.  **`Defect_Artifact`**
