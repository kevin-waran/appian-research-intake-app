# Research Study Intake & Approval App (Appian Community Edition)

A low-code workflow app for a **fictional** research organization, *Pinecone Research Lab*. Researchers submit study requests. Each request is screened, routed to a chosen scientific reviewer, sent for an extra ethics review when it's high risk, and approved or rejected. Every step is locked down by role and recorded in an audit history.

> All organizations, people, studies and data in this project are made up for portfolio purposes.
> Built entirely on free tools: Appian Community Edition and GitHub.

▶️ **Demo video:** *(coming soon)*
📦 **App package:** [`appian-package/`](appian-package/) *(see "Run it yourself")*

<!-- SCREENSHOTS: remove this comment line and the closing one below once the files exist in screenshots/
| Dashboard | Request summary |
|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Request summary](screenshots/request-summary.png) |
| **Audit history timeline** | **Approval process model** |
| ![History](screenshots/request-history.png) | ![Process model](screenshots/process-model.png) |
| **Request form with validation** | **Menu: researcher vs. admin** |
| ![Form](screenshots/request-form.png) | ![Menus](screenshots/menu-by-role.png) |
SCREENSHOTS -->

## Why this project
Many organizations moved old InfoPath forms to Power Apps using the same pattern: **form → saved list → routed approvals → audit trail**. This project rebuilds that pattern on a different platform, **Appian**, in a research-intake setting. The goal was to show that the pattern carries over between low-code platforms, not just the skills for one tool.

## What it does
| Feature | How it's built in Appian |
|---|---|
| Request form | Interface (SAIL) with field and cross-field validation, constant-driven choice lists, and a live "what happens next" preview |
| Saved requests | Record types with Appian-managed data; a filterable, searchable record list; summary and history record views |
| Routing to reviewers | Process model with group-assigned tasks, plus a scientific reviewer chosen by the coordinator |
| Approval stages | Screening → Scientific Review → (High risk: Ethics Review) → Final Approval, with a return-and-resubmit loop |
| Role-based access | 5 groups, record-level security on every record type (including rules through relationships), and no direct-edit actions |
| Audit history | An audit event written at every step by a reusable synchronous subprocess; a timeline view and an Excel-exportable audit report |
| Site & dashboard | Role-aware navigation, a personalized work queue, and a KPI dashboard that respects record-level security |

## Process
```mermaid
flowchart LR
    A[Researcher submits] --> B{Intake screening}
    B -- Missing info --> R[Returned for Changes]
    R -- Fix & resubmit --> B
    R -- Withdraw --> W[Withdrawn]
    B -- Complete + reviewer chosen --> C[Scientific Review]
    C --> D{High risk AND recommended?}
    D -- Yes --> E[Ethics Review] --> F[Final Approval]
    D -- No --> F
    F --> G[Approved]
    F --> H[Rejected]
```

## Roles & access
| Can they… | Researcher | Sci. Reviewer | Intake Coord. | Ethics Chair | Admin |
|---|:-:|:-:|:-:|:-:|:-:|
| Submit a request | ✅ | — | — | — | ✅ |
| See requests | Own | Assigned | All | All | All |
| Do review tasks | — | When chosen | Screening | Ethics + Final | — |
| Edit a request or history directly | ❌ | ❌ | ❌ | ❌ | ❌ |
| See the audit report | — | — | — | — | ✅ |

Every status change goes through the audited workflow. There is no "edit" back door.

## Data model
| Record type | Purpose |
|---|---|
| PRL Request Status | Lookup list of statuses (Submitted … Approved / Rejected / Withdrawn) |
| PRL Study Request | The request itself |
| PRL Review Decision | Each reviewer's decision and comments |
| PRL Audit Event | Append-only history: who changed what, from which status to which, and when |

```mermaid
erDiagram
    REQUEST_STATUS ||--o{ STUDY_REQUEST : "status"
    STUDY_REQUEST ||--o{ REVIEW_DECISION : "reviewDecisions"
    STUDY_REQUEST ||--o{ AUDIT_EVENT : "auditEvents"
```

## What's inside (Appian objects)
| Type | Count | Examples |
|---|:-:|---|
| Record types | 4 | Study Request, Review Decision, Audit Event, Request Status |
| Groups | 6 | Researchers, Intake Coordinators, Scientific Reviewers, Ethics Chairs, Administrators, All Users |
| Process models | 2 | Study Request Approval (main) · Save Step (reusable subprocess) |
| Interfaces | 10 | Request form, reviewer task form, summary, history, dashboard, work queue, status badge… |
| Expression rules | 11 | `PRL_ApplyDecision` (routing logic), audit/note builders, audit-integrity check… |
| Constants | 19 | Choice lists, status IDs, group references |
| Site | 1 | Pinecone Research Lab (6 role-aware pages) |

## Design decisions
- **All routing logic in one rule.** `PRL_ApplyDecision` maps *stage + decision + risk* to the next status. The process model only moves the baton, so the rules are testable without running the process.
- **One reusable "save step" subprocess.** It saves the request, the reviewer's note and the audit event the same way after every task, so no step can forget to log.
- **Audit events store status *names* as text.** History is a snapshot; renaming a status later doesn't rewrite the past.
- **Security on the data, not the screens.** Record-level security filters every list, page, chart and export automatically.
- **One reviewer form for four stages.** The choices change by stage. Comments are required for negative decisions.
- **Dashboard charts:** ranked bars in one colour with value labels, and no pie charts. Each chart shows one measure, so extra colours would only add noise.

## Testing
45 test cases: 21 automated expression-rule tests for the routing logic, an audit-integrity check, 10 end-to-end role-based scenarios, 8 security tests and 5 UI checks.
Plan: [`STEP-8-GUIDE.md`](STEP-8-GUIDE.md) · Results and bug log: [`testing/TEST-RESULTS.md`](testing/TEST-RESULTS.md)

## Run it yourself
1. Get a free Appian Community Edition environment at community.appian.com.
2. Import the package from [`appian-package/`](appian-package/) (in Appian Designer: **Import**). If a database script is included, run it first, or let Appian create the tables.
3. Add yourself to the PRL groups. Then use the `PRL_DataLoader` interface ([`appian-code/PRL_DataLoader.sail`](appian-code/PRL_DataLoader.sail)) to load the fictional sample data.
4. Or build it from scratch with the step-by-step guides below.

## Known limitations
- Built on Community Edition, which is meant for learning: not for real research data, and the environment can be switched off after inactivity.
- Notifications (email reminders, overdue alerts) are not included.
- Role tests depend on being able to create test users in Community Edition. See the test results for what was run.

## Ideas for next steps
- Email notifications and an escalation when a task waits more than 5 business days
- Document upload (consent forms, protocols) on the request
- Annual check-in process for approved studies
- An AI skill to summarize long study summaries for reviewers

## Build guides
| Step | Guide |
|---|---|
| 1–2 | [Application, groups, record types, sample data](STEP-1-2-GUIDE.md) |
| 3 | [Validated request form](STEP-3-GUIDE.md) |
| 4 | [Approval process and routing](STEP-4-GUIDE.md) |
| 5 | [Record views, history timeline, audit report](STEP-5-GUIDE.md) |
| 6 | [Role-based access and record-level security](STEP-6-GUIDE.md) |
| 7 | [Site, work queue, dashboard](STEP-7-GUIDE.md) |
| 8 | [Test plan](STEP-8-GUIDE.md) |
| 9 | [Package, README, demo video](STEP-9-GUIDE.md) |

All SAIL code is in [`appian-code/`](appian-code/). The sample data is in [`sample-data/`](sample-data/).

## Build progress
- [ ] Step 1–2 – Application, groups, record types, sample data
- [ ] Step 3 – Request form
- [ ] Step 4 – Approval process
- [ ] Step 5 – Record views & audit history
- [ ] Step 6 – Role-based access
- [ ] Step 7 – Site & dashboard
- [ ] Step 8 – Testing
- [ ] Step 9 – Package, screenshots, demo video
