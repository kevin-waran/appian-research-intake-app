# Test results: PRL Study Intake (Appian)

> Fictional data only. Test plan: [STEP-8-GUIDE.md](../STEP-8-GUIDE.md)

**Summary:** ___ / 45 passed · ___ failed · ___ not run
**Tested on:** Appian Community Edition, ____ (date)
**Tested by:** ____
**Test users available:** Yes / No (if No, explain: e.g. "Community Edition did not allow extra users; S01–S08 not run")

Result key: ✅ Pass · ❌ Fail · ⏭️ Not run (say why)

## Part 1: Automated rule tests

| ID | Test | Result | Date | Request # / notes | Evidence |
|---|---|:-:|---|---|---|
| T01 | Route: Low risk = 3 stages |  |  |  |  |
| T02 | Route: High risk includes Ethics Review |  |  |  |  |
| T03 | Choices: Screening |  |  |  |  |
| T04 | Choices: Final Approval |  |  |  |  |
| T05 | Choices: unknown stage = none |  |  |  |  |
| T06 | Request number format |  |  |  |  |
| T07 | Submit → Submitted |  |  |  |  |
| T08 | Screening Pass → In Scientific Review + reviewer saved |  |  |  |  |
| T09 | Screening Return → Returned |  |  |  |  |
| T10 | Resubmit → Submitted |  |  |  |  |
| T11 | Withdraw → Withdrawn + decision date |  |  |  |  |
| T12 | Low risk Recommend → Awaiting Final Approval |  |  |  |  |
| T13 | High risk Recommend → In Ethics Review |  |  |  |  |
| T14 | High risk Do Not Recommend → skips Ethics |  |  |  |  |
| T15 | Ethics Recommend → Awaiting Final Approval |  |  |  |  |
| T16 | Approve → Approved + decision date |  |  |  |  |
| T17 | Reject → Rejected |  |  |  |  |
| T18 | Nonsense decision → status unchanged |  |  |  |  |
| T19 | Status name of null = blank |  |  |  |  |
| T20 | Status name of 6 = Approved |  |  |  |  |
| T21 | Audit event built correctly |  |  |  |  |
| T22 | Audit integrity check returns {} |  |  |  |  |

## Part 3: End-to-end scenarios

| ID | Test | Result | Date | Request # / notes | Evidence |
|---|---|:-:|---|---|---|
| E01 | Easy yes (Low risk approved) |  |  |  |  |
| E02 | High-risk path with Ethics Review |  |  |  |  |
| E03 | High risk, scientist says no → Rejected |  |  |  |  |
| E04 | Returned, fixed, resubmitted → Approved |  |  |  |  |
| E05 | Returned, then withdrawn |  |  |  |  |
| E06 | Cancel saves nothing |  |  |  |  |
| E07 | Form validation rules |  |  |  |  |
| E08 | Reviewer form rules (reviewer + comment required) |  |  |  |  |
| E09 | Only the chosen reviewer gets the task |  |  |  |  |
| E10 | Request numbers unique and formatted |  |  |  |  |

## Part 4: Security

| ID | Test | Result | Date | Request # / notes | Evidence |
|---|---|:-:|---|---|---|
| S01 | Rob can't see Ria's requests |  |  |  |  |
| S02 | Ria can't see Rob's request |  |  |  |  |
| S03 | Reviewer can't see unassigned requests |  |  |  |  |
| S04 | Reviewer menu hides New Request / Audit / Access Check |  |  |  |  |
| S05 | No Edit buttons anywhere |  |  |  |  |
| S06 | Coordinator can't see Audit Report |  |  |  |  |
| S07 | Admin sees all + Excel export works |  |  |  |  |
| S08 | User with no PRL group sees nothing |  |  |  |  |

## Part 5: Look and feel

| ID | Test | Result | Date | Request # / notes | Evidence |
|---|---|:-:|---|---|---|
| U01 | Dashboard totals match the list |  |  |  |  |
| U02 | Progress bar matches status |  |  |  |  |
| U03 | History sort switch works |  |  |  |  |
| U04 | Home page right for each role |  |  |  |  |
| U05 | Readable on a phone-sized window |  |  |  |  |

## Bug log

| Bug # | Found in test | What went wrong | Fix | Re-tested? |
|---|---|---|---|:-:|
| B01 |  |  |  |  |
| B02 |  |  |  |  |
| B03 |  |  |  |  |
