# 1. Environment Setup and Data Model

| | |
|---|---|
| **Purpose** | Create the application, security groups, record types, relationships and sample data |
| **Prerequisites** | A free Appian Community Edition account |
| **Requirements covered** | REQ-02, REQ-07 (groups), REQ-08 (audit data model) |
| **Code used** | [`appian-code/PRL_DataLoader.sail`](../appian-code/PRL_DataLoader.sail) |

> **Note on UI labels.** Appian's designer labels change slightly between releases. Where a label in this guide differs from your environment, use the closest equivalent.

---

## 1.1 Environment

1. Register at **community.appian.com** and open the Community Edition environment.
2. Complete the onboarding survey and create a personal workspace before opening **Appian Designer**. Community members report that the *create record type from scratch* option is only available once this step is done.
3. The Community Edition environment includes a managed MariaDB database. No external database is required.

## 1.2 Application

In Appian Designer, select **New Application**:

| Field | Value |
|---|---|
| Name | `PRL Study Intake` |
| Prefix | `PRL` |
| Description | Fictional research study intake and approval application (portfolio project). |

Keep the default objects Appian generates (typically a `PRL Administrators` group, a `PRL Users`/`PRL All Users` group and application folders).

## 1.3 Security groups

Create each group with **New → Group** (type: Custom, visibility: Public).

| Group | Purpose | Parent |
|---|---|---|
| PRL All Users | All application users (use the generated *PRL Users* group if present) | — |
| PRL Researchers | Submit and track study requests | PRL All Users |
| PRL Intake Coordinators | Screen new requests for completeness | PRL All Users |
| PRL Scientific Reviewers | Assess scientific merit | PRL All Users |
| PRL Ethics Chairs | Ethics review and final decision | PRL All Users |
| PRL Administrators | Full access and application maintenance | — |

Add your own account to **PRL Administrators** and to every role group for development.

### Test users (optional)
If the environment allows additional users (**Admin Console → Users**), create:

| Username | Display name | Group |
|---|---|---|
| `ria.researcher` | Ria Researcher | PRL Researchers |
| `rob.researcher` | Rob Researcher | PRL Researchers |
| `ivan.intake` | Ivan Intake | PRL Intake Coordinators |
| `sam.reviewer` | Sam Reviewer | PRL Scientific Reviewers |
| `eva.ethics` | Eva Ethics | PRL Ethics Chairs |

These users are required for the security tests in the [test plan](07-test-plan.md). If the environment does not allow them, those tests are recorded as *Not run* with the reason.

## 1.4 Record types

Create each record type with **New → Record Type**, choosing the option where **Appian creates and manages the table** (codeless data modeling). Appian adds the `id` primary key automatically. Accept the common audit fields (`createdBy`, `createdOn`, `modifiedBy`, `modifiedOn`) if offered.

Field names must match exactly; the expression rules and interfaces reference them by name. Create the record types in the order below.

### PRL Request Status (lookup)
| Field | Type | Notes |
|---|---|---|
| id | Integer | Primary key |
| statusName | Text | |
| sortOrder | Integer | Display order |
| isClosed | Boolean | True for Approved, Rejected, Withdrawn |

### PRL Study Request
| Field | Type | Notes |
|---|---|---|
| id | Integer | Primary key |
| requestNumber | Text | Format `PRL-YYYY-####`, set by the workflow |
| studyTitle | Text | |
| studySummary | Text | Length 4000 where configurable |
| department | Text | Values from `PRL_DEPARTMENTS` |
| studyType | Text | Values from `PRL_STUDY_TYPES` |
| riskLevel | Text | Low, Medium, High |
| participantCount | Integer | |
| involvesMinors | Boolean | |
| usesPersonalData | Boolean | |
| fundingSource | Text | Values from `PRL_FUNDING_SOURCES` |
| estimatedBudget | Decimal | |
| proposedStartDate | Date | |
| proposedEndDate | Date | |
| statusId | Integer | Foreign key to Request Status |
| submittedBy | User | Set by the workflow |
| submittedOn | Date and Time | Set by the workflow |
| assignedReviewer | User | Set at screening |
| finalDecisionOn | Date and Time | Set when Approved, Rejected or Withdrawn |

### PRL Review Decision
| Field | Type | Notes |
|---|---|---|
| id | Integer | Primary key |
| studyRequestId | Integer | Foreign key to Study Request |
| reviewStage | Text | Screening, Scientific Review, Ethics Review, Final Approval |
| decision | Text | Pass, Return for Changes, Recommend, Do Not Recommend, Approve, Reject |
| comments | Text | Length 4000 where configurable |
| decidedBy | User | |
| decidedOn | Date and Time | |

### PRL Audit Event
| Field | Type | Notes |
|---|---|---|
| id | Integer | Primary key |
| studyRequestId | Integer | Foreign key to Study Request |
| eventType | Text | Submitted, Resubmitted, Decision Recorded, Withdrawn |
| oldStatus | Text | Status name before the event (snapshot) |
| newStatus | Text | Status name after the event (snapshot) |
| eventDetails | Text | Length 4000 where configurable |
| performedBy | User | |
| performedOn | Date and Time | |

**Design note.** Audit events store status *names* as text rather than foreign keys. The audit trail is a point-in-time snapshot and must not change if reference data is renamed later.

## 1.5 Relationships

| Record type | Relationship | Type | Target | Join |
|---|---|---|---|---|
| PRL Study Request | `status` | Many-to-one | PRL Request Status | statusId → id |
| PRL Study Request | `reviewDecisions` | One-to-many | PRL Review Decision | id → studyRequestId |
| PRL Study Request | `auditEvents` | One-to-many | PRL Audit Event | id → studyRequestId |
| PRL Review Decision | `studyRequest` | Many-to-one | PRL Study Request | studyRequestId → id |
| PRL Audit Event | `studyRequest` | Many-to-one | PRL Study Request | studyRequestId → id |

If Appian generates its own join field name, rename it to the name above or update the code references.

```mermaid
erDiagram
    REQUEST_STATUS ||--o{ STUDY_REQUEST : status
    STUDY_REQUEST ||--o{ REVIEW_DECISION : reviewDecisions
    STUDY_REQUEST ||--o{ AUDIT_EVENT : auditEvents
```

## 1.6 Sample data

The fictional dataset contains 8 statuses, 12 study requests, 20 review decisions and 33 audit events. Every status is represented. The same data is available as CSV in [`sample-data/`](../sample-data/).

1. Create an interface named `PRL_DataLoader` and paste [`appian-code/PRL_DataLoader.sail`](../appian-code/PRL_DataLoader.sail) in expression mode.
2. Optional: if test users exist, change `local!who` to `touser("ria.researcher")`, `touser("ivan.intake")`, `touser("sam.reviewer")` and `touser("eva.ethics")`. Otherwise every role is attributed to the current user.
3. In the preview, select buttons **1 → 4** once each, in order.

The loader relies on sequential IDs starting at 1 and must be run against empty tables only. After loading, restrict `PRL_DataLoader` to PRL Administrators or delete it (see [Security](05-security.md#55-no-direct-edit-paths)).

## 1.7 Verification

| Check | Expected |
|---|---|
| Groups exist | 6 PRL groups; current user in all of them |
| Record types | 4 record types with the fields above |
| Relationships | 5 relationships; Study Request shows 3 |
| Data preview | 8 / 12 / 20 / 33 rows |
| Status IDs | Submitted = 1 … Withdrawn = 8 (used by constants in [section 3](03-approval-workflow.md)) |

## Troubleshooting

| Symptom | Resolution |
|---|---|
| No *create from scratch* option for record types | Complete the Community Edition onboarding survey and workspace setup, then retry |
| Loader references show as invalid | A record type or field name differs from this guide. Re-select it with the `recordType!` picker. |
| Loader step fails part-way | Empty the affected tables, then rerun from step 1 |
