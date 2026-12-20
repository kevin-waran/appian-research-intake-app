# 2. Study Request Form

| | |
|---|---|
| **Purpose** | Build the validated intake form and its reference data |
| **Prerequisites** | [Section 1](01-setup-and-data-model.md) complete |
| **Requirements covered** | REQ-01, REQ-05 (route preview) |
| **Code used** | [`PRL_StudyRequestForm.sail`](../appian-code/PRL_StudyRequestForm.sail), [`PRL_GetApprovalRoute.sail`](../appian-code/PRL_GetApprovalRoute.sail) |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 2.1 Constants

Create with **New → Constant**. Values are case-sensitive and must match the sample data.

| Constant | Type | Array | Value |
|---|---|:-:|---|
| `PRL_DEPARTMENTS` | Text | Yes | Cardiology, Neurology, Oncology, Pediatrics, Public Health, Sports Medicine |
| `PRL_STUDY_TYPES` | Text | Yes | Survey, Observational, Clinical Trial, Data-Only Review |
| `PRL_RISK_LEVELS` | Text | Yes | Low, Medium, High |
| `PRL_FUNDING_SOURCES` | Text | Yes | Internal, Government Grant, Foundation, Industry Sponsor |
| `PRL_MIN_LEAD_DAYS` | Integer | No | 14 |
| `PRL_SUMMARY_MIN_LENGTH` | Integer | No | 50 |

If the constant editor expects an expression for array values, use list syntax, for example:
```
{"Cardiology", "Neurology", "Oncology", "Pediatrics", "Public Health", "Sports Medicine"}
```

**Design note.** Choice lists live in constants rather than in the interface, so a value is maintained in one place and reused by forms, validation and reports.

## 2.2 Expression rule: `PRL_GetApprovalRoute`

Returns the review stages a request will pass through, based on risk level. It drives the form's route preview and the request summary's progress indicator.

| Rule input | Type |
|---|---|
| riskLevel | Text |

Code: [`appian-code/PRL_GetApprovalRoute.sail`](../appian-code/PRL_GetApprovalRoute.sail). Covered by test cases UT-01 and UT-02.

## 2.3 Interface: `PRL_StudyRequestForm`

| Rule input | Type |
|---|---|
| record | Record type: PRL Study Request |
| cancel | Boolean |

Paste [`appian-code/PRL_StudyRequestForm.sail`](../appian-code/PRL_StudyRequestForm.sail) in expression mode.

### Layout and behaviour
| Section | Fields | Validation |
|---|---|---|
| About the study | Title, summary, department, study type, funding source, estimated budget | Summary ≥ `PRL_SUMMARY_MIN_LENGTH` characters; budget ≥ 0 |
| Participants and risk | Participant count, minors (Y/N), personal data (Y/N), risk level | 1–100,000 participants; studies with minors cannot be Low risk; clinical trials cannot be Low risk |
| Route preview | "What happens after you submit" | Recalculates when the risk level changes |
| Timeline | Proposed start and end dates | Start ≥ today + `PRL_MIN_LEAD_DAYS`; end after start |
| Confirmation | Accuracy attestation | Required |

The form is reused for the **resubmission** task in the approval workflow. When the record already has an `id`, the title becomes *"Update and resubmit: PRL-…"* and the secondary button becomes **Withdraw request**.

### Fields excluded by design
`requestNumber`, `statusId`, `submittedBy`, `submittedOn`, `assignedReviewer` and `finalDecisionOn` are set only by the workflow. Users cannot set or change status directly.

## 2.4 Verification

Covered by test case **E2E-07** in the [test plan](07-test-plan.md). Quick checks in the interface preview:

| Input | Expected |
|---|---|
| Submit with no values | Required-field messages on all mandatory fields |
| Summary of 10 characters | "Please write at least 50 characters (you have 10)." |
| Minors = Yes, Risk = Low | "Studies with people under 18 can't be Low risk…" |
| Study type = Clinical Trial, Risk = Low | "Clinical trials can't be Low risk…" |
| Risk = High | Route preview lists 4 stages, including Ethics Review |
| Start date = tomorrow | Start-date lead-time message |
| End date before start date | "End date must be after the start date." |
| Cancel on an empty form | Closes without validation |

## Troubleshooting

| Symptom | Resolution |
|---|---|
| `placeholder` parameter rejected | Older releases use `placeholderLabel` |
| Card `style: "INFO"` rejected | Use `"STANDARD"` |
| `rule!PRL_GetApprovalRoute` invalid | Create the rule (2.2) before the interface |
