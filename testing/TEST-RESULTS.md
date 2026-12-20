# Test Results

Test plan: [docs/07-test-plan.md](../docs/07-test-plan.md)

## Summary

| Level | Cases | Passed | Failed | Not run |
|---|:-:|:-:|:-:|:-:|
| Unit (UT) | 21 | 0 | 0 | 21 |
| Data integrity (DI) | 1 | 0 | 0 | 1 |
| End-to-end (E2E) | 10 | 0 | 0 | 10 |
| Security (SEC) | 8 | 0 | 0 | 8 |
| User interface (UI) | 5 | 0 | 0 | 5 |
| **Total** | **45** | **0** | **0** | **45** |

| | |
|---|---|
| Test cycle | 1 |
| Environment | Appian Community Edition |
| Execution dates | Pending |
| Tester | Kevin Waran |
| Test users available | To be confirmed. If unavailable, SEC-01 – SEC-08 are recorded as *Not run* with the reason. |

Status values: **Pass**, **Fail**, **Not run** (with the reason in Notes). Evidence refers to files in `screenshots/` or `testing/evidence/`.

## Unit tests

| ID | Title | Status | Date | Notes / request # | Evidence |
|---|---|---|---|---|---|
| UT-01 | Low risk has three stages | Not run |  |  |  |
| UT-02 | High risk includes Ethics Review | Not run |  |  |  |
| UT-03 | Screening choices | Not run |  |  |  |
| UT-04 | Final Approval choices | Not run |  |  |  |
| UT-05 | Unknown stage returns no choices | Not run |  |  |  |
| UT-06 | Request number format | Not run |  |  |  |
| UT-07 | Submission | Not run |  |  |  |
| UT-08 | Screening pass assigns reviewer | Not run |  |  |  |
| UT-09 | Screening return | Not run |  |  |  |
| UT-10 | Resubmission | Not run |  |  |  |
| UT-11 | Withdrawal closes request | Not run |  |  |  |
| UT-12 | Low risk recommend skips ethics | Not run |  |  |  |
| UT-13 | High risk recommend requires ethics | Not run |  |  |  |
| UT-14 | High risk not recommended skips ethics | Not run |  |  |  |
| UT-15 | Ethics review completes | Not run |  |  |  |
| UT-16 | Approval closes request | Not run |  |  |  |
| UT-17 | Rejection | Not run |  |  |  |
| UT-18 | Unrecognized decision leaves status unchanged | Not run |  |  |  |
| UT-19 | Null status returns blank | Not run |  |  |  |
| UT-20 | Status name lookup | Not run |  |  |  |
| UT-21 | Audit event content | Not run |  |  |  |

## Data integrity

| ID | Title | Status | Date | Notes / request # | Evidence |
|---|---|---|---|---|---|
| DI-01 | Audit history matches current status | Not run |  |  |  |

## End-to-end tests

| ID | Title | Status | Date | Notes / request # | Evidence |
|---|---|---|---|---|---|
| E2E-01 | Low-risk approval | Not run |  |  |  |
| E2E-02 | High-risk approval with ethics review | Not run |  |  |  |
| E2E-03 | High risk not recommended | Not run |  |  |  |
| E2E-04 | Return and resubmit | Not run |  |  |  |
| E2E-05 | Return and withdraw | Not run |  |  |  |
| E2E-06 | Cancel new request | Not run |  |  |  |
| E2E-07 | Form validation | Not run |  |  |  |
| E2E-08 | Review form validation | Not run |  |  |  |
| E2E-09 | Task routed to selected reviewer | Not run |  |  |  |
| E2E-10 | Request numbering | Not run |  |  |  |

## Security tests

| ID | Title | Status | Date | Notes / request # | Evidence |
|---|---|---|---|---|---|
| SEC-01 | Researcher isolation (other researcher) | Not run |  |  |  |
| SEC-02 | Researcher isolation (reverse) | Not run |  |  |  |
| SEC-03 | Reviewer sees assigned requests only | Not run |  |  |  |
| SEC-04 | Reviewer navigation | Not run |  |  |  |
| SEC-05 | No direct-edit actions | Not run |  |  |  |
| SEC-06 | Audit report restricted | Not run |  |  |  |
| SEC-07 | Administrator audit access and export | Not run |  |  |  |
| SEC-08 | No role, no access | Not run |  |  |  |

## User interface tests

| ID | Title | Status | Date | Notes / request # | Evidence |
|---|---|---|---|---|---|
| UI-01 | Dashboard accuracy | Not run |  |  |  |
| UI-02 | Progress indicator | Not run |  |  |  |
| UI-03 | History ordering | Not run |  |  |  |
| UI-04 | Work queue by role | Not run |  |  |  |
| UI-05 | Narrow viewport | Not run |  |  |  |

## Defect log

| Defect | Test case | Description | Root cause | Fix | Re-test |
|---|---|---|---|---|---|
| — | — | No defects recorded | | | |
