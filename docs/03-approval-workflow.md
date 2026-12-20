# 3. Approval Workflow

| | |
|---|---|
| **Purpose** | Implement the multi-stage approval process, routing logic and audit logging |
| **Prerequisites** | Sections [1](01-setup-and-data-model.md) and [2](02-request-form.md) complete |
| **Requirements covered** | REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-08 |
| **Code used** | `PRL_ApplyDecision`, `PRL_BuildAuditEvent`, `PRL_BuildReviewDecision`, `PRL_FormatRequestNumber`, `PRL_GetDecisionChoices`, `PRL_GetStatusName`, `PRL_PrepareNewRequest`, `PRL_ReviewTaskForm` (all in [`appian-code/`](../appian-code/)) |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 3.1 Process overview

```mermaid
flowchart TD
    S([Start form: PRL_StudyRequestForm]) --> C{Cancelled?}
    C -- Yes --> E0([End: nothing saved])
    C -- No --> A[Create request, assign number]
    A --> SC[[Screening<br/>PRL Intake Coordinators]]
    SC --> R{Returned?}
    R -- Yes --> FX[[Fix and resubmit<br/>Submitting researcher]]
    FX --> W{Withdrawn?}
    W -- Yes --> E1([End: Withdrawn])
    W -- No --> SC
    R -- No --> SR[[Scientific Review<br/>Assigned reviewer]]
    SR --> H{Next status = In Ethics Review?}
    H -- Yes --> ER[[Ethics Review<br/>PRL Ethics Chairs]]
    ER --> FA
    H -- No --> FA[[Final Approval<br/>PRL Ethics Chairs]]
    FA --> E2([End: Approved or Rejected])
```

**Architecture.**
- **Routing logic** is centralized in the expression rule `PRL_ApplyDecision`, which maps *stage + decision + risk level* to the next status. The process model moves work between participants but holds no business rules of its own.
- **Persistence and audit logging** run in the reusable subprocess `PRL Save Step`, called synchronously after every task. Each call saves the request, records the reviewer's decision (for review stages) and appends an audit event, so no step can omit the audit entry.

## 3.2 Constants

| Constant | Type | Value |
|---|---|---|
| `PRL_STATUS_SUBMITTED` | Integer | 1 |
| `PRL_STATUS_RETURNED` | Integer | 2 |
| `PRL_STATUS_IN_SCIENTIFIC_REVIEW` | Integer | 3 |
| `PRL_STATUS_IN_ETHICS_REVIEW` | Integer | 4 |
| `PRL_STATUS_AWAITING_FINAL_APPROVAL` | Integer | 5 |
| `PRL_STATUS_APPROVED` | Integer | 6 |
| `PRL_STATUS_REJECTED` | Integer | 7 |
| `PRL_STATUS_WITHDRAWN` | Integer | 8 |
| `PRL_GROUP_INTAKE_COORDINATORS` | Group | PRL Intake Coordinators |
| `PRL_GROUP_SCIENTIFIC_REVIEWERS` | Group | PRL Scientific Reviewers |
| `PRL_GROUP_ETHICS_CHAIRS` | Group | PRL Ethics Chairs |

Status values must match the IDs in **PRL Request Status**. Confirm them in the data preview.

## 3.3 Status transition rules

Implemented in [`PRL_ApplyDecision`](../appian-code/PRL_ApplyDecision.sail):

| Stage | Decision | New status | Notes |
|---|---|---|---|
| Submission | Submit | Submitted | |
| Screening | Pass | In Scientific Review | Stores the selected reviewer in `assignedReviewer` |
| Screening | Return for Changes | Returned for Changes | Comment required |
| Resubmission | Resubmit | Submitted | Returns to Screening |
| Resubmission | Withdraw | Withdrawn | Sets `finalDecisionOn` |
| Scientific Review | Recommend | In Ethics Review (High risk) / Awaiting Final Approval (other) | Risk-based routing |
| Scientific Review | Do Not Recommend | Awaiting Final Approval | Comment required; the Chair decides |
| Ethics Review | Recommend / Do Not Recommend | Awaiting Final Approval | |
| Final Approval | Approve | Approved | Sets `finalDecisionOn` |
| Final Approval | Reject | Rejected | Comment required; sets `finalDecisionOn` |
| Any | Unrecognized value | Unchanged | Defensive default |

## 3.4 Expression rules

Create in this order (dependencies first). Rule inputs are listed in each file's header comment.

| Rule | Responsibility | Tests |
|---|---|---|
| [`PRL_GetStatusName`](../appian-code/PRL_GetStatusName.sail) | Status ID → name | UT-19, UT-20 |
| [`PRL_FormatRequestNumber`](../appian-code/PRL_FormatRequestNumber.sail) | `PRL-YYYY-####` | UT-06 |
| [`PRL_PrepareNewRequest`](../appian-code/PRL_PrepareNewRequest.sail) | Stamps submitter and submission time | E2E-01 |
| [`PRL_GetDecisionChoices`](../appian-code/PRL_GetDecisionChoices.sail) | Decision options per stage | UT-03 – UT-05 |
| [`PRL_ApplyDecision`](../appian-code/PRL_ApplyDecision.sail) | Status transition logic (3.3) | UT-07 – UT-18 |
| [`PRL_BuildReviewDecision`](../appian-code/PRL_BuildReviewDecision.sail) | Builds a Review Decision record | E2E-01 |
| [`PRL_BuildAuditEvent`](../appian-code/PRL_BuildAuditEvent.sail) | Builds an Audit Event record | UT-21 |

## 3.5 Interface: `PRL_ReviewTaskForm`

A single task form used for all four review stages.

| Rule input | Type |
|---|---|
| request | Record type: PRL Study Request |
| stage | Text |
| decision | Text |
| comments | Text |
| actor | User |
| reviewer | User |

Behaviour:
- Request details are read-only.
- Earlier review decisions are listed for context.
- Decision options come from `PRL_GetDecisionChoices(stage)`.
- On **Screening → Pass**, a user picker limited to `PRL_GROUP_SCIENTIFIC_REVIEWERS` is shown and required.
- Comments are required for *Return for Changes*, *Do Not Recommend* and *Reject*.
- On submit, the current user is saved to `actor` for the audit trail.

Also re-paste the latest [`PRL_StudyRequestForm`](../appian-code/PRL_StudyRequestForm.sail), which supports the resubmission mode.

## 3.6 Subprocess: `PRL Save Step`

**Process variables**

| Variable | Type | Parameter |
|---|---|:-:|
| request | PRL Study Request | Yes |
| stage | Text | Yes |
| decision | Text | Yes |
| comments | Text | Yes |
| actor | User | Yes |
| reviewer | User | Yes |
| oldStatusId | Integer | No |

**Nodes**

| # | Node | Configuration |
|---|---|---|
| 1 | Start | — |
| 2 | Script Task *Capture old status* | `pv!request[recordType!PRL Study Request.fields.statusId]` → `pv!oldStatusId` |
| 3 | Script Task *Apply decision* | `rule!PRL_ApplyDecision(request: pv!request, stage: pv!stage, decision: pv!decision, reviewer: pv!reviewer)` → `pv!request` |
| 4 | Write Records *Save request* | Records: `pv!request` |
| 5 | XOR *Review stage?* | `contains({"Screening", "Scientific Review", "Ethics Review", "Final Approval"}, pv!stage)`: true → 6, else → 7 |
| 6 | Write Records *Save review decision* | `rule!PRL_BuildReviewDecision(request: pv!request, stage: pv!stage, decision: pv!decision, comments: pv!comments, actor: pv!actor)` |
| 7 | Write Records *Save audit event* | `rule!PRL_BuildAuditEvent(request: pv!request, oldStatusId: pv!oldStatusId, stage: pv!stage, decision: pv!decision, actor: pv!actor)` |
| 8 | End | — |

The old status is captured in a separate node *before* the decision is applied, so each audit event records an accurate before → after transition.

## 3.7 Main process: `PRL Study Request Approval`

**Process variables:** `request` (PRL Study Request, parameter), `cancel` (Boolean), `decision` (Text), `comments` (Text), `actor` (User), `reviewer` (User).

**Start form:** `PRL_StudyRequestForm`, with `record` → `pv!request` and `cancel` → `pv!cancel`.

In the table, `SR.` abbreviates `recordType!PRL Study Request.fields.`.

| # | Node | Configuration |
|---|---|---|
| 1 | Start | Start form as above |
| 2 | XOR *Cancelled?* | `a!defaultValue(pv!cancel, false)` → End *Cancelled*; else → 3 |
| 3 | Script Task *Stamp submitter* | `rule!PRL_PrepareNewRequest(request: pv!request, submitter: pp!initiator)` → `pv!request` |
| 4 | Write Records *Create request* | Records: `pv!request`; output *Records Updated* → `pv!request` (use `index(ac!RecordsUpdated, 1, null)` if a single value is required) |
| 5 | Script Task *Assign request number* | `a!update(pv!request, recordType!PRL Study Request.fields.requestNumber, rule!PRL_FormatRequestNumber(id: pv!request[SR.id], submittedOn: pv!request[SR.submittedOn]))` → `pv!request` |
| 6 | Sub-Process *Save: Submission* | stage `"Submission"`, decision `"Submit"`, actor `pp!initiator` |
| 7 | User Input Task *Screening* | Form `PRL_ReviewTaskForm`; assignee `cons!PRL_GROUP_INTAKE_COORDINATORS`; inputs request = `pv!request`, stage = `"Screening"`; decision/comments/actor/reviewer saved to the matching process variables with empty initial values |
| 8 | Sub-Process *Save: Screening* | stage `"Screening"`, decision `pv!decision`, comments `pv!comments`, actor `pv!actor`, reviewer `pv!reviewer` |
| 9 | XOR *Returned?* | `pv!request[SR.statusId] = cons!PRL_STATUS_RETURNED` → 10; else → 13 |
| 10 | User Input Task *Fix and resubmit* | Form `PRL_StudyRequestForm`; assignee `pv!request[SR.submittedBy]`; record ↔ `pv!request`; cancel = `false` → `pv!cancel` |
| 11 | Sub-Process *Save: Resubmission* | stage `"Resubmission"`, decision `if(pv!cancel, "Withdraw", "Resubmit")`, actor `pv!request[SR.submittedBy]` |
| 12 | XOR *Withdrawn?* | `pv!cancel` → End *Withdrawn*; else → 7 |
| 13 | User Input Task *Scientific Review* | Assignee `pv!request[SR.assignedReviewer]`; stage `"Scientific Review"` |
| 14 | Sub-Process *Save: Scientific Review* | stage `"Scientific Review"` |
| 15 | XOR *Ethics review required?* | `pv!request[SR.statusId] = cons!PRL_STATUS_IN_ETHICS_REVIEW` → 16; else → 18 |
| 16 | User Input Task *Ethics Review* | Assignee `cons!PRL_GROUP_ETHICS_CHAIRS`; stage `"Ethics Review"` |
| 17 | Sub-Process *Save: Ethics Review* | stage `"Ethics Review"` → 18 |
| 18 | User Input Task *Final Approval* | Assignee `cons!PRL_GROUP_ETHICS_CHAIRS`; stage `"Final Approval"` |
| 19 | Sub-Process *Save: Final Approval* | stage `"Final Approval"` |
| 20 | End *Decided* | — |

**Every Sub-Process node:**
- Process model: `PRL Save Step`.
- **Run synchronously** enabled.
- Inputs: map `request` plus the values in the table; leave the rest empty.
- Output: child `request` → parent `pv!request`.

**Task display names:** use expressions such as `"Screening: " & pv!request[SR.requestNumber]`.

## 3.8 Record action

On **PRL Study Request**, add a list action *New Study Request* that starts `PRL Study Request Approval`. Visibility is configured in [Security](05-security.md).

## 3.9 Verification

Covered by test cases UT-06 – UT-21 and E2E-01 – E2E-10 in the [test plan](07-test-plan.md).

## Troubleshooting

| Symptom | Resolution |
|---|---|
| `a!update` rejects a record field reference | Use the field name as text, e.g. `"statusId"` |
| Task not assigned | Check that `assignedReviewer` was set at Screening and the assignee belongs to the group |
| Request saved without audit events | Confirm the Sub-Process runs synchronously and its inputs are mapped |
| Status not updated in the parent | Map the Sub-Process output `request` → `pv!request` |
| Node error in monitoring | Open the process instance, select the failed node and review the error details |
