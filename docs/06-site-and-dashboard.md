# 6. Site, Work Queue and Dashboard

| | |
|---|---|
| **Purpose** | Provide role-aware navigation, a personal work queue and KPI reporting |
| **Prerequisites** | Sections [1](01-setup-and-data-model.md)–[5](05-security.md) complete |
| **Requirements covered** | REQ-09, REQ-10 |
| **Code used** | [`PRL_KpiTile`](../appian-code/PRL_KpiTile.sail), [`PRL_Dashboard`](../appian-code/PRL_Dashboard.sail), [`PRL_WorkQueue`](../appian-code/PRL_WorkQueue.sail) |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 6.1 Dashboard: `PRL_Dashboard`

No rule inputs. Uses the reusable `PRL_KpiTile` interface (inputs: `label`, `value`, `caption`).

| Element | Definition |
|---|---|
| Total requests | Count of visible requests |
| In progress | Requests not Approved, Rejected or Withdrawn |
| Approved | Requests with status Approved |
| Average time to decision | Mean business days (`networkdays`) from `submittedOn` to `finalDecisionOn` for Approved and Rejected requests |
| Requests by status | Bar chart, ranked descending |
| Requests by department | Bar chart, ranked descending |
| Requests by risk level | Bar chart, ranked descending |
| New requests per month | Column chart by month of `submittedOn` |

**Visualization choices**
- Bar charts instead of pie charts, because bar lengths are compared more accurately than angles.
- A single series colour per chart, with value labels and no legend, because each chart encodes one measure.
- All queries respect record-level security: researchers see their own figures, administrators see all.

With the sample data and an administrator account: 12 total, 7 in progress, 3 approved.

## 6.2 Work queue: `PRL_WorkQueue`

No rule inputs. Lists requests awaiting action by the current user's roles:

| Role | Requests shown |
|---|---|
| Researcher | Own requests with status *Returned for Changes* |
| Intake Coordinator | Status *Submitted* |
| Scientific Reviewer | Status *In Scientific Review* and `assignedReviewer` = current user |
| Ethics Chair | Status *In Ethics Review* or *Awaiting Final Approval* |

Rows link to the request record and are sorted by submission date, oldest first. Users open the tasks themselves from the Tasks inbox.

## 6.3 Site: *Pinecone Research Lab*

**New → Site**

| Setting | Value |
|---|---|
| Name | Pinecone Research Lab |
| URL stub | `pinecone` |
| Branding | Neutral header colour (e.g. `#1F4D3A`). Do not use any real organization's branding. |
| Security | PRL Administrators: Administrator; PRL All Users: Viewer |
| Tasks | Enable task access in the site header where available; otherwise use Tempo Tasks |

**Pages**

| # | Page | Type | Target | Visibility |
|---|---|---|---|---|
| 1 | Home | Interface | `rule!PRL_WorkQueue()` | All users |
| 2 | Dashboard | Interface | `rule!PRL_Dashboard()` | All users |
| 3 | Study Requests | Record type | PRL Study Request | All users |
| 4 | New Request | Action | PRL Study Request Approval | `or(rule!PRL_GetCurrentUserRoles().isResearcher, rule!PRL_GetCurrentUserRoles().isAdmin)` |
| 5 | Audit Report | Record type | PRL Audit Event | `rule!PRL_GetCurrentUserRoles().isAdmin` |
| 6 | Access Check | Interface | `rule!PRL_AccessCheck()` | `rule!PRL_GetCurrentUserRoles().isAdmin` |

If page visibility accepts groups only, use: New Request → Researchers and Administrators; Audit Report and Access Check → Administrators.

## 6.4 Verification

Covered by test cases SEC-04, SEC-06, SEC-07 and UI-01 – UI-05 in the [test plan](07-test-plan.md).

## Troubleshooting

| Symptom | Resolution |
|---|---|
| Chart field invalid for status | Reference `recordType!PRL Study Request.relationships.status.fields.statusName` through the picker |
| `a!colorSchemeCustom`, `showDataLabels` or `showIntervalsWithNoData` rejected | Remove the parameter; the defaults are acceptable |
| `networkdays` unavailable | Use `tointeger(end - start)` and label the KPI in calendar days |
| Average time shows "—" | No Approved or Rejected requests are visible |
| Work queue empty for all roles | Confirm the status constants match the Request Status IDs |
