# Research Study Intake & Approval App (Appian)

A low-code workflow application for a **fictional** research organization, *Pinecone Research Lab*. Researchers submit study requests. Each request is screened, routed to a selected scientific reviewer, sent for an additional ethics review when it's high risk, and approved or rejected by an Ethics Chair. Access is role-based, and every status change is recorded in an append-only audit history.

> All organizations, people, studies and data in this project are fictional.
> Built with free tools only: Appian Community Edition and GitHub.

## Background
Many organizations migrated InfoPath forms to Power Apps using a common pattern: **form → stored records → routed approvals → audit trail**. This project implements that pattern on **Appian**, in a research-intake setting, to show the approach carries over between low-code platforms.

## Features
| Capability | Implementation |
|---|---|
| Request intake | SAIL interface with field- and cross-field validation, constant-driven choice lists and a risk-based route preview |
| Record management | Four record types with Appian-managed data, relationships, a filterable/searchable record list and summary/history views |
| Reviewer routing | Group-assigned tasks plus a scientific reviewer chosen by the intake coordinator |
| Approval stages | Screening → Scientific Review → Ethics Review (High risk) → Final Approval, with return-and-resubmit and withdrawal paths |
| Role-based access | Five role groups, record-level security on all record types, no direct-edit actions |
| Audit history | Append-only audit events written by a reusable synchronous subprocess; timeline view and Excel-exportable audit report |
| Reporting | Role-aware site, personal work queue, KPI dashboard (including average business days to decision) |

## Process
```mermaid
flowchart LR
    A[Researcher submits] --> B{Intake screening}
    B -- Missing information --> R[Returned for Changes]
    R -- Resubmit --> B
    R -- Withdraw --> W[Withdrawn]
    B -- Complete, reviewer assigned --> C[Scientific Review]
    C --> D{High risk and recommended?}
    D -- Yes --> E[Ethics Review] --> F[Final Approval]
    D -- No --> F
    F --> G[Approved]
    F --> H[Rejected]
```

## Access model
| Capability | Researcher | Scientific Reviewer | Intake Coordinator | Ethics Chair | Administrator |
|---|:-:|:-:|:-:|:-:|:-:|
| Submit a request | ✔ | — | — | — | ✔ |
| View requests | Own | Assigned | All | All | All |
| Review tasks | — | When assigned | Screening | Ethics, Final | — |
| Edit requests or history directly | ✘ | ✘ | ✘ | ✘ | ✘ |
| Audit report and export | — | — | — | — | ✔ |

All status changes go through the audited workflow. Full details: [docs/05-security.md](docs/05-security.md).

## Data model
| Record type | Purpose |
|---|---|
| PRL Request Status | Status reference data |
| PRL Study Request | The study request |
| PRL Review Decision | Reviewer decisions and comments |
| PRL Audit Event | Append-only history of status changes: who, when, from and to |

```mermaid
erDiagram
    REQUEST_STATUS ||--o{ STUDY_REQUEST : status
    STUDY_REQUEST ||--o{ REVIEW_DECISION : reviewDecisions
    STUDY_REQUEST ||--o{ AUDIT_EVENT : auditEvents
```

## Application objects
| Type | Count | Examples |
|---|:-:|---|
| Record types | 4 | Study Request, Review Decision, Audit Event, Request Status |
| Groups | 6 | Researchers, Intake Coordinators, Scientific Reviewers, Ethics Chairs, Administrators, All Users |
| Process models | 2 | Study Request Approval; Save Step (reusable subprocess) |
| Interfaces | 10 | Request form, review task form, summary and history views, dashboard, work queue, status badge |
| Expression rules | 11 | `PRL_ApplyDecision` (routing), audit/decision builders, audit-integrity check |
| Constants | 19 | Choice lists, status IDs, group references |
| Site | 1 | Pinecone Research Lab, six role-aware pages |

## Design decisions
- **Centralized routing logic.** `PRL_ApplyDecision` maps stage, decision and risk level to the next status, so routing is unit-testable independently of the process model.
- **Single persistence path.** A synchronous subprocess saves the request, the reviewer's decision and the audit event after every task, so no stage can skip audit logging.
- **Snapshot audit records.** Audit events store status names as text, so history is unaffected by later reference-data changes.
- **Data-layer security.** Record-level security filters every list, view, chart and export automatically.
- **One review form for four stages.** The decision options change by stage, and comments are mandatory for negative decisions.
- **Dashboard design.** Ranked single-colour bar charts with value labels; no pie charts.

## Documentation
| # | Guide |
|---|---|
| 1 | [Environment setup and data model](docs/01-setup-and-data-model.md) |
| 2 | [Study request form](docs/02-request-form.md) |
| 3 | [Approval workflow](docs/03-approval-workflow.md) |
| 4 | [Record views, record list and audit reporting](docs/04-record-views-and-audit.md) |
| 5 | [Security and role-based access](docs/05-security.md) |
| 6 | [Site, work queue and dashboard](docs/06-site-and-dashboard.md) |
| 7 | [Test plan (45 test cases)](docs/07-test-plan.md) |
| 8 | [Packaging and release](docs/08-packaging-and-release.md) |

Source code (SAIL expressions): [`appian-code/`](appian-code/) · Sample data: [`sample-data/`](sample-data/)

## Testing
The [test plan](docs/07-test-plan.md) defines 45 test cases traced to 10 requirements:
- 21 unit tests on the routing and audit rules
- 1 data-integrity check
- 10 end-to-end scenarios
- 8 security tests
- 5 UI tests

Execution results and the defect log are recorded in [`testing/TEST-RESULTS.md`](testing/TEST-RESULTS.md).

## Project status
| Area | Status |
|---|---|
| Requirements, design and documentation | Complete |
| SAIL code and sample data | Complete |
| Build in Appian Community Edition | In progress |
| Test execution | Pending |
| Application package, screenshots and demo | Pending |

## Running the project
1. Create a free Appian Community Edition environment at community.appian.com.
2. Follow the guides in [`docs/`](docs/) in order, or import the application package from [`appian-package/`](appian-package/) once it's published.
3. Load the fictional sample data with `PRL_DataLoader` ([guide 1.6](docs/01-setup-and-data-model.md#16-sample-data)).

## Known limitations
- Community Edition is intended for learning and is not suitable for real research data. Environments may be deactivated after inactivity.
- Notifications and escalations are out of scope.
- Security tests require additional test users, which Community Edition may restrict.

## Future enhancements
- Email notifications and escalation of tasks pending more than five business days
- Document upload (protocols, consent forms)
- Annual review process for approved studies
