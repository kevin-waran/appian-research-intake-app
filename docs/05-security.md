# 5. Security and Role-Based Access

| | |
|---|---|
| **Purpose** | Apply least-privilege access at the object, record, process and action level |
| **Prerequisites** | Sections [1](01-setup-and-data-model.md)–[4](04-record-views-and-audit.md) complete |
| **Requirements covered** | REQ-07, REQ-08, REQ-10 |
| **Code used** | [`PRL_GetCurrentUserRoles`](../appian-code/PRL_GetCurrentUserRoles.sail), [`PRL_AccessCheck`](../appian-code/PRL_AccessCheck.sail) |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 5.1 Access matrix

| Capability | Researcher | Scientific Reviewer | Intake Coordinator | Ethics Chair | Administrator |
|---|:-:|:-:|:-:|:-:|:-:|
| Submit a request | ✔ | — | — | — | ✔ |
| View study requests | Own | Assigned | All | All | All |
| View review decisions and history | Own requests | Assigned requests | All | All | All |
| Screening task | — | — | ✔ | — | — |
| Scientific Review task | — | When assigned | — | — | — |
| Ethics Review / Final Approval tasks | — | — | — | ✔ | — |
| Resubmit or withdraw a returned request | Own | — | — | — | — |
| Edit a request or its status directly | ✘ | ✘ | ✘ | ✘ | ✘ |
| Edit or delete audit history | ✘ | ✘ | ✘ | ✘ | ✘ |
| Audit report and export | — | — | — | — | ✔ |
| Modify application design | — | — | — | — | ✔ |

## 5.2 Supporting objects

| Object | Type | Value / purpose |
|---|---|---|
| `PRL_GROUP_ADMINISTRATORS` | Constant (Group) | PRL Administrators |
| `PRL_GROUP_RESEARCHERS` | Constant (Group) | PRL Researchers |
| `PRL_GetCurrentUserRoles` | Expression rule | Returns `isAdmin`, `isResearcher`, `isCoordinator`, `isReviewer`, `isChair` for the current user |
| `PRL_AccessCheck` | Interface | Shows the current user's roles and the number of requests, decisions and audit events visible to them. Used for security verification. |

## 5.3 Object security

Configure through the application's **Security Summary**.

| Objects | PRL Administrators | PRL All Users |
|---|---|---|
| Application | Administrator | Viewer |
| Record types (all four) | Administrator | Viewer |
| Interfaces, expression rules, constants | Administrator | Viewer |
| Groups | Administrator | Default |
| Process model *PRL Study Request Approval* | Administrator | — (see 5.6) |
| Process model *PRL Save Step* | Administrator | Initiator |

Viewer rights on record types grant access to the object only. Row visibility is controlled by record-level security (5.4).

## 5.4 Record-level security

Rules are additive: a user in several groups receives the union of their rules.

**PRL Study Request**

| Rule | Groups | Records |
|---|---|---|
| 1 | Administrators, Intake Coordinators, Ethics Chairs | All |
| 2 | Scientific Reviewers | `assignedReviewer` = current user |
| 3 | Researchers | `submittedBy` = current user |

**PRL Review Decision and PRL Audit Event** (conditions evaluated through the `studyRequest` relationship)

| Rule | Groups | Records |
|---|---|---|
| 1 | Administrators, Intake Coordinators, Ethics Chairs | All |
| 2 | Scientific Reviewers | `studyRequest.assignedReviewer` = current user |
| 3 | Researchers | `studyRequest.submittedBy` = current user |

**PRL Request Status:** no rules; reference data visible to all users.

**Fallback.** If related-record conditions are not supported in your release, restrict Review Decision and Audit Event to rule 1 only and record this as a known limitation. Researchers and reviewers will then see no decision history.

Because security is enforced at the data layer, all record lists, record views, charts, queries and exports are filtered automatically.

## 5.5 No direct-edit paths

| Record type | Allowed actions |
|---|---|
| PRL Study Request | *New Study Request* only. Remove any generated update/edit/delete actions. |
| PRL Review Decision | None |
| PRL Audit Event | None |
| PRL Request Status | None (maintained by administrators in the designer) |

Restrict `PRL_DataLoader` to PRL Administrators or delete it after loading sample data.

## 5.6 Process and action security

| Item | Configuration |
|---|---|
| *PRL Study Request Approval* | PRL Researchers: Initiator; PRL Administrators: Administrator |
| *New Study Request* action visibility | `or(rule!PRL_GetCurrentUserRoles().isResearcher, rule!PRL_GetCurrentUserRoles().isAdmin)` |
| Tasks | Assigned to a group or a specific user in the process model (section 3.7) |

## 5.7 Verification

Security is verified by test cases SEC-01 – SEC-08 in the [test plan](07-test-plan.md), using the test users from section 1.3. Before testing, remove your own account from all role groups except PRL Administrators.

Expected `PRL_AccessCheck` counts with the sample data loaded as the test users, plus one request submitted by `rob.researcher` and not yet screened:

| User | Requests | Review decisions | Audit events |
|---|:-:|:-:|:-:|
| ria.researcher | 12 | 20 | 33 |
| rob.researcher | 1 | 0 | 1 |
| sam.reviewer | 9 | 19 | 29 |
| ivan.intake | 13 | 20 | 34 |
| eva.ethics | 13 | 20 | 34 |
| User in no PRL group | 0 | 0 | 0 |

**Note.** System administrators may bypass record-level security. Run the security tests as standard users.

## Troubleshooting

| Symptom | Resolution |
|---|---|
| Researcher sees no requests | Check rule 3 uses `submittedBy` and the user is in PRL Researchers |
| Reviewer cannot open an assigned request | `assignedReviewer` must be set at Screening |
| History empty for researchers | Related-record conditions are not applied (see the fallback in 5.4) |
| *New Study Request* missing for researchers | Grant PRL Researchers *Initiator* on the process model |
