# 4. Record Views, Record List and Audit Reporting

| | |
|---|---|
| **Purpose** | Present each request with its status, progress, decisions and full audit history; configure the record list and audit report |
| **Prerequisites** | Section [3](03-approval-workflow.md) complete |
| **Requirements covered** | REQ-08, REQ-09, REQ-10 |
| **Code used** | [`PRL_GetUserName`](../appian-code/PRL_GetUserName.sail), [`PRL_StatusTag`](../appian-code/PRL_StatusTag.sail), [`PRL_StudyRequestSummary`](../appian-code/PRL_StudyRequestSummary.sail), [`PRL_StudyRequestHistory`](../appian-code/PRL_StudyRequestHistory.sail) |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 4.1 Reusable components

| Object | Type | Inputs | Purpose |
|---|---|---|---|
| `PRL_GetUserName` | Expression rule | user (User) | Display name ("Ria Researcher") |
| `PRL_StatusTag` | Interface | statusId (Integer) | Status badge with a consistent colour per state |

Status badge colours:

| Status | Colour |
|---|---|
| Approved | Green `#117A3D` |
| Rejected | Red `#B42318` |
| Returned for Changes | Amber `#B54708` |
| Withdrawn | Grey `#6B7280` |
| All in-progress states | Blue `#1D4ED8` |

## 4.2 Summary view: `PRL_StudyRequestSummary`

Rule input: `record` (PRL Study Request).

| Section | Content |
|---|---|
| Header | Status badge, request number, submission date and submitter, assigned reviewer |
| Alert | Shown only when status is *Returned for Changes* |
| Approval progress | Milestone steps from `PRL_GetApprovalRoute` plus *Decided*: 5 steps for High risk, 4 otherwise |
| Study details | All submitted fields, read-only |
| Reviewer notes | All Review Decisions, oldest first |

## 4.3 History view: `PRL_StudyRequestHistory`

Rule input: `record` (PRL Study Request).

A chronological timeline of every Audit Event for the request. Each entry shows:
- an event icon
- the event type
- *old status → new status*
- details
- who performed it and when

Users can sort oldest-first or newest-first. The view is read-only. Audit events are only ever inserted by the workflow, never updated.

## 4.4 Record type configuration: PRL Study Request

**Record views**

| View | Interface expression |
|---|---|
| Summary | `rule!PRL_StudyRequestSummary(record: rv!record)` |
| History | `rule!PRL_StudyRequestHistory(record: rv!record)` |

**Record title**
```
rv!record[recordType!PRL Study Request.fields.requestNumber] & ": " & rv!record[recordType!PRL Study Request.fields.studyTitle]
```

**Record list**

| Setting | Value |
|---|---|
| Columns | Request # (links to the record), Title, Department, Risk, Status (via `status → statusName`), Submitted, Submitted by |
| Default sort | submittedOn, descending |
| User filters | Status (via relationship), Department, Risk level |
| Search fields | requestNumber, studyTitle |

## 4.5 Audit report: PRL Audit Event record list

| Setting | Value |
|---|---|
| Columns | Request # (via `studyRequest → requestNumber`), Event, Old status, New status, Details, Performed by, Performed on |
| Default sort | performedOn, descending |
| User filters | Event type; date range on performedOn (where supported) |
| Export | Export to Excel enabled |

Access to this report is limited to administrators in [Security](05-security.md) and [Site](06-site-and-dashboard.md).

## 4.6 Verification

| Record (sample data) | Expected summary |
|---|---|
| 1, Low risk, Approved | Green badge; progress on *Decided*; 3 reviewer notes |
| 4, High risk, In Ethics Review | Blue badge; 5-step progress on *Ethics Review* |
| 7, High risk, Returned | Amber badge and returned alert |
| 6, Submitted | Progress on step 1; no reviewer notes |

Covered by test cases UI-02 and UI-03 and by SEC-07 (export) in the [test plan](07-test-plan.md).

## Troubleshooting

| Symptom | Resolution |
|---|---|
| Icon name rejected | Choose an equivalent icon from the interface designer's icon picker |
| `a!milestoneField` parameter rejected | Use only `steps` and `active` |
| Status column empty in the list | Select `statusName` through the `status` relationship |
| Summary view blank | The view expression must pass `rv!record` |
