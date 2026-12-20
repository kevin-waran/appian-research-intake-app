# 7. Test Plan

| | |
|---|---|
| **Scope** | Routing logic, data integrity, end-to-end workflow, security and user interface |
| **Total test cases** | 45: 21 unit, 1 data integrity, 10 end-to-end, 8 security, 5 UI |
| **Results** | Recorded in [`testing/TEST-RESULTS.md`](../testing/TEST-RESULTS.md) |
| **Code used** | [`PRL_CheckAuditIntegrity`](../appian-code/PRL_CheckAuditIntegrity.sail) |

---

## 7.1 Requirements

| ID | Requirement |
|---|---|
| REQ-01 | Researchers submit a study request through a validated form |
| REQ-02 | Each request is stored as a record with a unique request number |
| REQ-03 | Intake screening can pass a request or return it for changes; returned requests can be resubmitted or withdrawn |
| REQ-04 | The intake coordinator routes each passed request to a specific scientific reviewer |
| REQ-05 | High-risk requests recommended by the scientific reviewer require an additional ethics review |
| REQ-06 | An Ethics Chair makes the final approve/reject decision |
| REQ-07 | Access is role-based; users see only the records their role permits |
| REQ-08 | Every status change is recorded in an append-only audit history |
| REQ-09 | Users can view request details, progress, decisions, a request list and a dashboard |
| REQ-10 | Administrators can review and export the full audit history |

## 7.2 Traceability

| Requirement | Test cases |
|---|---|
| REQ-01 | UT-01, UT-02, E2E-06, E2E-07 |
| REQ-02 | UT-06, UT-07, E2E-01, E2E-10 |
| REQ-03 | UT-03, UT-05, UT-09, UT-10, UT-11, UT-18, E2E-04, E2E-05, E2E-08 |
| REQ-04 | UT-08, E2E-01, E2E-08, E2E-09 |
| REQ-05 | UT-01, UT-02, UT-12, UT-13, UT-14, UT-15, E2E-02, E2E-03 |
| REQ-06 | UT-04, UT-16, UT-17, E2E-01, E2E-03 |
| REQ-07 | SEC-01 – SEC-06, SEC-08, UI-04 |
| REQ-08 | UT-19, UT-20, UT-21, DI-01, E2E-04, SEC-05, UI-03 |
| REQ-09 | UI-01, UI-02, UI-03, UI-05 |
| REQ-10 | SEC-06, SEC-07 |

## 7.3 Approach

| Level | Method |
|---|---|
| Unit (UT) | Saved expression-rule test cases with assertions; run together from the application's test-case runner |
| Data integrity (DI) | Expression rule `PRL_CheckAuditIntegrity`, run as an administrator before and after end-to-end testing |
| End-to-end (E2E) | Manual execution through the site, as the role named in each step |
| Security (SEC) | Manual execution as test users with a single role each |
| User interface (UI) | Manual inspection |

**Environment.** Appian Community Edition; application `PRL Study Intake`; fictional sample data from [section 1.6](01-setup-and-data-model.md#16-sample-data).

**Entry criteria.** Sections 1–6 built; sample data loaded; status constants match the Request Status IDs.

**Exit criteria.** All executed tests pass, or failures are logged with a fix and a re-test in the defect log. Tests that cannot be executed are recorded as *Not run* with a reason.

**Notation for unit tests**
- `REQ(risk, status)` is a request input constructed in the test, for example:
  ```
  recordType!PRL Study Request(
    recordType!PRL Study Request.fields.riskLevel: "High",
    recordType!PRL Study Request.fields.statusId: 3
  )
  ```
- `SID` is `fv!output[recordType!PRL Study Request.fields.statusId]`.

---

## 7.4 Unit tests (21)

### PRL_GetApprovalRoute
| ID | Title | Inputs | Assertion |
|---|---|---|---|
| UT-01 | Low risk has three stages | riskLevel `"Low"` | `length(fv!output) = 3` |
| UT-02 | High risk includes Ethics Review | riskLevel `"High"` | `and(length(fv!output) = 4, contains(fv!output, "Ethics Review"))` |

### PRL_GetDecisionChoices
| ID | Title | Inputs | Assertion |
|---|---|---|---|
| UT-03 | Screening choices | stage `"Screening"` | `joinarray(fv!output, ",") = "Pass,Return for Changes"` |
| UT-04 | Final Approval choices | stage `"Final Approval"` | `joinarray(fv!output, ",") = "Approve,Reject"` |
| UT-05 | Unknown stage returns no choices | stage `"Unknown"` | `length(fv!output) = 0` |

### PRL_FormatRequestNumber
| ID | Title | Inputs | Assertion |
|---|---|---|---|
| UT-06 | Request number format | id `13`, submittedOn `datetime(2026, 11, 2, 9, 0, 0)` | `fv!output = "PRL-2026-0013"` |

### PRL_ApplyDecision
| ID | Title | request | stage | decision | reviewer | Assertion |
|---|---|---|---|---|---|---|
| UT-07 | Submission | `REQ("Low", null)` | Submission | Submit | — | `SID = cons!PRL_STATUS_SUBMITTED` |
| UT-08 | Screening pass assigns reviewer | `REQ("Low", 1)` | Screening | Pass | `loggedInUser()` | `and(SID = cons!PRL_STATUS_IN_SCIENTIFIC_REVIEW, fv!output[recordType!PRL Study Request.fields.assignedReviewer] = loggedInUser())` |
| UT-09 | Screening return | `REQ("Low", 1)` | Screening | Return for Changes | — | `SID = cons!PRL_STATUS_RETURNED` |
| UT-10 | Resubmission | `REQ("Low", 2)` | Resubmission | Resubmit | — | `SID = cons!PRL_STATUS_SUBMITTED` |
| UT-11 | Withdrawal closes request | `REQ("Low", 2)` | Resubmission | Withdraw | — | `and(SID = cons!PRL_STATUS_WITHDRAWN, a!isNotNullOrEmpty(fv!output[recordType!PRL Study Request.fields.finalDecisionOn]))` |
| UT-12 | Low risk recommend skips ethics | `REQ("Low", 3)` | Scientific Review | Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| UT-13 | High risk recommend requires ethics | `REQ("High", 3)` | Scientific Review | Recommend | — | `SID = cons!PRL_STATUS_IN_ETHICS_REVIEW` |
| UT-14 | High risk not recommended skips ethics | `REQ("High", 3)` | Scientific Review | Do Not Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| UT-15 | Ethics review completes | `REQ("High", 4)` | Ethics Review | Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| UT-16 | Approval closes request | `REQ("Low", 5)` | Final Approval | Approve | — | `and(SID = cons!PRL_STATUS_APPROVED, a!isNotNullOrEmpty(fv!output[recordType!PRL Study Request.fields.finalDecisionOn]))` |
| UT-17 | Rejection | `REQ("Low", 5)` | Final Approval | Reject | — | `SID = cons!PRL_STATUS_REJECTED` |
| UT-18 | Unrecognized decision leaves status unchanged | `REQ("Low", 3)` | Screening | Unknown | — | `SID = 3` |

### PRL_GetStatusName and PRL_BuildAuditEvent
| ID | Title | Rule | Inputs | Assertion |
|---|---|---|---|---|
| UT-19 | Null status returns blank | PRL_GetStatusName | statusId `null` | `fv!output = ""` |
| UT-20 | Status name lookup | PRL_GetStatusName | statusId `6` | `fv!output = "Approved"` |
| UT-21 | Audit event content | PRL_BuildAuditEvent | request `REQ("Low", 3)`, oldStatusId `1`, stage `"Screening"`, decision `"Pass"`, actor `loggedInUser()` | `and(fv!output[recordType!PRL Audit Event.fields.oldStatus] = "Submitted", fv!output[recordType!PRL Audit Event.fields.newStatus] = "In Scientific Review", fv!output[recordType!PRL Audit Event.fields.eventType] = "Decision Recorded")` |

UT-19 – UT-21 read the Request Status table and require the sample data.

---

## 7.5 Data integrity test (1)

| ID | Title | Procedure | Expected result |
|---|---|---|---|
| DI-01 | Audit history matches current status | As an administrator, evaluate `rule!PRL_CheckAuditIntegrity()` before and after E2E testing (saved test case assertion: `length(fv!output) = 0`) | Empty list: every request has at least one audit event, and its latest event's new status equals its current status |

---

## 7.6 End-to-end tests (10)

Users: ria (Researcher), ivan (Intake Coordinator), sam (Scientific Reviewer), eva (Ethics Chair). Without test users, perform every step as the administrator and record the limitation.

| ID | Title | Steps | Expected result |
|---|---|---|---|
| E2E-01 | Low-risk approval | 1. ria submits a Low-risk request. 2. ivan: Screening → Pass, selects sam. 3. sam: Recommend. 4. eva: Final Approval → Approve. | Status Approved; request number assigned; 3 review decisions; 4 audit events; no Ethics Review task created |
| E2E-02 | High-risk approval with ethics review | 1. ria submits a High-risk request. 2. ivan: Pass, selects sam. 3. sam: Recommend. 4. eva: Ethics Review → Recommend. 5. eva: Final Approval → Approve. | Ethics Review task created at step 4; status Approved; 4 review decisions; 5 audit events; summary shows 5 progress steps |
| E2E-03 | High risk not recommended | 1. ria submits High risk. 2. ivan: Pass. 3. sam: Do Not Recommend (with comment). 4. eva: Final Approval → Reject (with comment). | No Ethics Review task; status Rejected; `finalDecisionOn` populated |
| E2E-04 | Return and resubmit | 1. ria submits Low risk. 2. ivan: Return for Changes (with comment). 3. ria opens *Fix and resubmit*, edits, resubmits. 4. ivan: Pass. 5. sam: Recommend. 6. eva: Approve. | Request appears in ria's work queue after step 2; audit trail contains *Returned for Changes* and *Resubmitted*; status Approved |
| E2E-05 | Return and withdraw | 1. ria submits. 2. ivan: Return for Changes. 3. ria selects *Withdraw request*. | Status Withdrawn; `finalDecisionOn` populated; no further tasks |
| E2E-06 | Cancel new request | ria opens *New Request* and selects Cancel. | No record, decision or audit event created |
| E2E-07 | Form validation | ria attempts to submit: (a) minors with Low risk; (b) Clinical Trial with Low risk; (c) start date tomorrow; (d) end before start; (e) summary under 50 characters; (f) unchecked confirmation. | Each case displays its validation message and blocks submission |
| E2E-08 | Review form validation | ivan attempts to submit: (a) Pass with no reviewer selected; (b) Return for Changes with no comment. | Both submissions blocked with a message |
| E2E-09 | Task routed to selected reviewer | After E2E-01 step 2, check the task lists of sam, ivan and eva. | Only sam has the Scientific Review task |
| E2E-10 | Request numbering | Compare the request numbers created in E2E-01 – E2E-05. | All unique, sequential and in the format `PRL-YYYY-####` |

---

## 7.7 Security tests (8)

Precondition: test users exist; the administrator account is removed from all role groups except PRL Administrators; rob.researcher has submitted one request that has not been screened.

| ID | Title | User | Steps | Expected result |
|---|---|---|---|---|
| SEC-01 | Researcher isolation (other researcher) | rob.researcher | Search the request list, dashboard and Access Check counts for ria's requests | ria's requests not visible anywhere |
| SEC-02 | Researcher isolation (reverse) | ria.researcher | Search for rob's request | Not visible |
| SEC-03 | Reviewer sees assigned requests only | sam.reviewer | Look for rob's unscreened request; compare Access Check counts with [section 5.7](05-security.md#57-verification) | Not visible; counts match the expected values |
| SEC-04 | Reviewer navigation | sam.reviewer | Inspect the site menu | No New Request, Audit Report or Access Check pages |
| SEC-05 | No direct-edit actions | ria.researcher | Inspect the request list, summary, history, decisions and audit entries for edit or delete actions | None available |
| SEC-06 | Audit report restricted | ivan.intake | Inspect the site menu | No Audit Report page |
| SEC-07 | Administrator audit access and export | Administrator | Open Access Check and Audit Report; export to Excel | All rows visible; export file downloads and opens |
| SEC-08 | No role, no access | User in no PRL group | Open the site and the request list | No requests visible, or the site is not accessible |

---

## 7.8 User interface tests (5)

| ID | Title | Steps | Expected result |
|---|---|---|---|
| UI-01 | Dashboard accuracy | As administrator, compare dashboard KPIs with the filtered request list | Totals, in-progress and approved counts match |
| UI-02 | Progress indicator | Open requests in each status | Active milestone matches the status (section 4.6) |
| UI-03 | History ordering | On a request's History view, toggle oldest/newest first | Order reverses; all events present |
| UI-04 | Work queue by role | Open Home as each test user | Each user sees only the items defined in section 6.2 |
| UI-05 | Narrow viewport | Open Home, Dashboard and a request at a phone-sized browser width | Content remains readable and usable |

---

## 7.9 Defect management

Record each failure in the defect log in [`testing/TEST-RESULTS.md`](../testing/TEST-RESULTS.md):
- defect ID
- test case
- description
- root cause
- fix
- re-test result

A defect is closed only when its test case passes on re-test.
