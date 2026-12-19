# Step 8 — The full test run

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

Before you show your toy to anyone, you **play with it every possible way** to make sure nothing breaks:

1. **Robot tests** 🤖: Appian checks the "routing brain" by itself, over and over, in one click. If you change something later and break it, the robot tells you.
2. **Pretend-play tests** 🎭: you act out each person (researcher, reviewer, chair…) and walk a slip through every path.
3. **Lock tests** 🔐: try to open drawers you shouldn't be able to open.
4. **Sticker-chart check** 📝: a helper counts the stickers and makes sure the history matches reality.
5. **Write down what happened** ✍️ in [`testing/TEST-RESULTS.md`](testing/TEST-RESULTS.md). A filled-in results sheet is **proof** for your portfolio.

---

## Part 1: Robot tests (expression rule test cases)

Appian can **save test cases** on an expression rule and run them all at once.

**How to add one** 🔎:
1. Open the expression rule → find the **Test Cases** / test inputs area.
2. Type the inputs from the table → click **Test** → check the output.
3. Click **Save test case** (or *Save as test case*). Give it the ID as its name, e.g. `T08 Screening Pass`.
4. Add an **assertion**: 🔎 choose *custom assertion / expression* and paste the **Assertion** from the table. It uses `fv!output` (the rule's answer).

**How to run them all** 🔎: in your application, look for **Run test cases** / **Expression rule tests** (often in the application's menu or settings). It runs every saved test and shows ✅ / ❌.

### Shortcut used in the tables
- **`REQ(risk, status)`** means type this as the `request` input:
  ```
  recordType!PRL Study Request(
    recordType!PRL Study Request.fields.riskLevel: "High",
    recordType!PRL Study Request.fields.statusId: 3
  )
  ```
  (change "High" and 3 to the values in the table). It's a pretend request made up on the spot. No database needed!
- **`SID`** means `fv!output[recordType!PRL Study Request.fields.statusId]`.

### `PRL_GetApprovalRoute`
| ID | Input | Assertion |
|---|---|---|
| T01 | riskLevel `"Low"` | `length(fv!output) = 3` |
| T02 | riskLevel `"High"` | `and(length(fv!output) = 4, contains(fv!output, "Ethics Review"))` |

### `PRL_GetDecisionChoices`
| ID | Input | Assertion |
|---|---|---|
| T03 | stage `"Screening"` | `joinarray(fv!output, ",") = "Pass,Return for Changes"` |
| T04 | stage `"Final Approval"` | `joinarray(fv!output, ",") = "Approve,Reject"` |
| T05 | stage `"Banana"` | `length(fv!output) = 0` |

### `PRL_FormatRequestNumber`
| ID | Input | Assertion |
|---|---|---|
| T06 | id `13`, submittedOn `datetime(2026, 11, 2, 9, 0, 0)` | `fv!output = "PRL-2026-0013"` |

### `PRL_ApplyDecision` ⭐ the routing brain
| ID | request | stage | decision | reviewer | Assertion |
|---|---|---|---|---|---|
| T07 | `REQ("Low", null)` | Submission | Submit | — | `SID = cons!PRL_STATUS_SUBMITTED` |
| T08 | `REQ("Low", 1)` | Screening | Pass | `loggedInUser()` | `and(SID = cons!PRL_STATUS_IN_SCIENTIFIC_REVIEW, fv!output[recordType!PRL Study Request.fields.assignedReviewer] = loggedInUser())` |
| T09 | `REQ("Low", 1)` | Screening | Return for Changes | — | `SID = cons!PRL_STATUS_RETURNED` |
| T10 | `REQ("Low", 2)` | Resubmission | Resubmit | — | `SID = cons!PRL_STATUS_SUBMITTED` |
| T11 | `REQ("Low", 2)` | Resubmission | Withdraw | — | `and(SID = cons!PRL_STATUS_WITHDRAWN, a!isNotNullOrEmpty(fv!output[recordType!PRL Study Request.fields.finalDecisionOn]))` |
| T12 | `REQ("Low", 3)` | Scientific Review | Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| T13 | `REQ("High", 3)` | Scientific Review | Recommend | — | `SID = cons!PRL_STATUS_IN_ETHICS_REVIEW` |
| T14 | `REQ("High", 3)` | Scientific Review | Do Not Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| T15 | `REQ("High", 4)` | Ethics Review | Recommend | — | `SID = cons!PRL_STATUS_AWAITING_FINAL_APPROVAL` |
| T16 | `REQ("Low", 5)` | Final Approval | Approve | — | `and(SID = cons!PRL_STATUS_APPROVED, a!isNotNullOrEmpty(fv!output[recordType!PRL Study Request.fields.finalDecisionOn]))` |
| T17 | `REQ("Low", 5)` | Final Approval | Reject | — | `SID = cons!PRL_STATUS_REJECTED` |
| T18 | `REQ("Low", 3)` | Screening | Maybe | — | `SID = 3` *(nonsense decision → status doesn't change)* |

### `PRL_GetStatusName` and `PRL_BuildAuditEvent` (these read the status list from the database)
| ID | Rule | Input | Assertion |
|---|---|---|---|
| T19 | PRL_GetStatusName | statusId `null` | `fv!output = ""` |
| T20 | PRL_GetStatusName | statusId `6` | `fv!output = "Approved"` |
| T21 | PRL_BuildAuditEvent | request `REQ("Low", 3)`, oldStatusId `1`, stage `"Screening"`, decision `"Pass"`, actor `loggedInUser()` | `and(fv!output[recordType!PRL Audit Event.fields.oldStatus] = "Submitted", fv!output[recordType!PRL Audit Event.fields.newStatus] = "In Scientific Review", fv!output[recordType!PRL Audit Event.fields.eventType] = "Decision Recorded")` |

🧒 **Why robot tests matter:** T13 vs T12 proves "High risk goes to Ethics, Low risk skips it" in **one second**, every time, forever. In interviews, say: *"I wrote 21 automated test cases for the routing logic."*

---

## Part 2: The history check (data integrity)

**New → Expression Rule** → `PRL_CheckAuditIntegrity` (no rule inputs). Code: [`appian-code/PRL_CheckAuditIntegrity.sail`](appian-code/PRL_CheckAuditIntegrity.sail)

For **every** request, it checks:
1. that it has at least one sticker
2. that the **latest** sticker's "new status" matches the request's status **right now**

| ID | Assertion | Meaning |
|---|---|---|
| T22 | `length(fv!output) = 0` | ✅ Every request's history adds up |

If it returns messages like *"PRL-2026-0014: status is 'Approved' but history ends at 'Awaiting Final Approval'"*, a sticker was missed. Check the Sub-Process in Step 4. Run this **as an admin** (non-admins only see their own rows).

Run it **again after Part 3**, once all your new test requests are in.

---

## Part 3: Pretend-play (end-to-end scenarios)

Use the **site** from Step 7. If you have test users, log in as the person in the **Who** column. If not, do every step as yourself. Write the request number each test creates in the results sheet.

| ID | Scenario | Who → does what | Expected result |
|---|---|---|---|
| E01 | **Easy yes** | ria: New Request, **Low** risk → ivan: Screening **Pass**, choose sam → sam: **Recommend** → eva: Final **Approve** | Status **Approved** · 3 notes · 4 stickers · no Ethics step · new number PRL-…-00xx |
| E02 | **High-risk path** | ria: **High** risk → ivan: Pass (sam) → sam: Recommend → eva: **Ethics Review** appears → Recommend → eva: Approve | **Approved** · 4 notes · 5 stickers · progress bar had **5** steps |
| E03 | **High risk, scientist says no** | ria: High → ivan: Pass → sam: **Do Not Recommend** → eva: Final Approval (**no** Ethics step) → Reject | **Rejected** · Ethics Review skipped |
| E04 | **Send back, then fix** | ria: Low → ivan: **Return for Changes** *(comment required)* → ria: Home shows it 🟠 → edit + resubmit → ivan: Pass → sam: Recommend → eva: Approve | Stickers include **Returned for Changes** and **Resubmitted** · ends **Approved** |
| E05 | **Send back, then give up** | ria → ivan: Return → ria: **Withdraw request** | **Withdrawn** · finalDecisionOn filled in · no more tasks |
| E06 | **Cancel** | ria: open New Request → Cancel | **Nothing** saved (record count unchanged) |
| E07 | **Form rules** | ria: try the Step 3 checks: under-18s + Low risk, Clinical Trial + Low risk, start date tomorrow, end before start | Each shows its red message; can't submit |
| E08 | **Reviewer rules** | ivan: choose **Pass** but no reviewer → submit · choose **Return** with no comment → submit | Both blocked with a message |
| E09 | **Right person gets the task** | After ivan picks sam in E01: check **eva** and **ivan** do **not** get the Scientific Review task | Only sam has it |
| E10 | **Request numbers** | Compare the numbers of E01–E05 | All different, in order, format `PRL-YYYY-####` |

---

## Part 4: Lock tests (security)

*(Needs test users from Step 6. If you don't have them, mark these "Not run: Community Edition user limit" in the results sheet. That's an honest result.)*

| ID | Who | Try to… | Expected |
|---|---|---|---|
| S01 | rob.researcher | Find Ria's requests in Study Requests, Dashboard and search | **Not visible** anywhere |
| S02 | ria.researcher | Find Rob's request | **Not visible** |
| S03 | sam.reviewer | See a request **not** assigned to sam (e.g. a fresh Submitted one) | **Not visible** |
| S04 | sam.reviewer | Find the **New Request**, **Audit Report**, **Access Check** tabs | **Not in the menu** |
| S05 | ria.researcher | Find any **Edit** button on a request, review note or history entry | **None** exist |
| S06 | ivan.intake | Open the Audit Report tab | **Not in the menu** (admins only) |
| S07 | admin (you) | Open **Access Check**, then the Audit Report → Export to Excel | Sees all rows · export works |
| S08 | a user in **no** PRL group | Open the site | Sees **0** requests (or can't open the site) |

---

## Part 5: Quick look-and-feel checks

| ID | Check | Expected |
|---|---|---|
| U01 | Dashboard numbers vs. Study Requests list (as admin) | Totals match |
| U02 | A request's Summary progress bar vs. its status | On the right step |
| U03 | History tab "Newest first" switch | Order flips |
| U04 | Home page as each role | Shows only that role's waiting items |
| U05 | Site on a **phone-sized** browser window | Still readable (Appian adapts the columns) |

---

## Part 6: Write it all down

Fill in [`testing/TEST-RESULTS.md`](testing/TEST-RESULTS.md):
- **Result:** ✅ Pass / ❌ Fail / ⏭️ Not run (with the reason)
- **Evidence:** a screenshot file name, e.g. `screenshots/E02-ethics-step.png`
- **Bugs:** anything that failed goes in the **Bug log** at the bottom, with what you changed to fix it. Then re-test it.

🧒 **A failed test isn't bad.** Finding and fixing a bug, and writing that down, is exactly what real testers do. *"Found 3 defects during testing and fixed them"* is a **great** interview story.

---

## ✅ Step 8 done when
- [ ] 21 rule test cases saved (T01–T21) and all ✅ when run together
- [ ] `PRL_CheckAuditIntegrity` returns `{}` (T22), before **and** after the scenarios
- [ ] E01–E10 run
- [ ] S01–S08 run (or honestly marked "Not run")
- [ ] U01–U05 checked
- [ ] `testing/TEST-RESULTS.md` filled in, with screenshots in `screenshots/`
- [ ] The **summary line** at the top of the results file filled in (e.g. "37 / 45 passed, 8 not run")

**What you can now say you did:** "Wrote a test plan covering 45 cases: 21 automated expression-rule tests for the routing logic, an automated audit-integrity check, 10 end-to-end role-based scenarios, 8 security tests and 5 UI checks. Documented results and defects in the project repository."

**Next up — Step 9 (the last one!):** export the app package as a backup, finish the README with screenshots, record a 2–3 minute demo video, and update your resume.
