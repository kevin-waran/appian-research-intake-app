# Step 4 — The approval process (passing the slip from grown-up to grown-up)

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.
> This is the **biggest** step. Take it one part at a time: 4a → 4h.

## 🧒 The 5-year-old version

Think of a **relay race**. The permission slip is the baton.

1. The researcher hands in the slip. It gets a **number** (PRL-2026-0013) and a sticker: *"Submitted."*
2. The **helper** (Intake Coordinator) checks it's filled in properly.
   - Something's missing? 🔙 The slip goes **back to the researcher** to fix, and then it's handed in again.
   - All good? The helper **picks which teacher** (Scientific Reviewer) gets it next.
3. The **teacher** reads the science and says "I recommend it" or "I don't."
4. Is it a **scary** (High-risk) study? Then the **Ethics Chair** looks at it too.
5. The **principal** (Ethics Chair) says the final **yes ✅ or no ❌**.

Every time someone holds the baton, they put a **sticker** on the chart (an Audit Event). If they made a decision, they also write a **note** (a Review Decision).

In Appian, this relay race is called a **process model**. It's a flowchart you draw with boxes and arrows.

---

## The flowchart you'll build

```mermaid
flowchart TD
    S([Researcher fills in the form]) --> C{Cancelled?}
    C -- yes --> E0([End: nothing saved])
    C -- no --> A[Save request + give it a number]
    A --> SC[[Task: Screening<br/>Intake Coordinators]]
    SC --> R{Returned?}
    R -- yes --> FX[[Task: Fix and resubmit<br/>the researcher]]
    FX --> W{Withdrawn?}
    W -- yes --> E1([End: Withdrawn])
    W -- no --> SC
    R -- no --> SR[[Task: Scientific Review<br/>the chosen reviewer]]
    SR --> H{High risk AND recommended?}
    H -- yes --> ER[[Task: Ethics Review<br/>Ethics Chairs]]
    ER --> FA
    H -- no --> FA[[Task: Final Approval<br/>Ethics Chairs]]
    FA --> E2([End: Approved or Rejected])
```

After **every** task, a small helper process called **PRL Save Step** runs. It:
1. works out the new status (using the "routing brain" rule)
2. saves the request
3. saves the reviewer's note
4. adds a sticker to the audit history

We build that helper **once** and reuse it 6 times. Appian calls this a **subprocess**, and it's a great thing to mention in interviews.

---

## 4a. More constants

**New → Constant** for each one.

**Status numbers.** These match the statuses you loaded in Step 2½. Check them in *PRL Request Status → Data Preview*.

| Name | Type | Value |
|---|---|---|
| `PRL_STATUS_SUBMITTED` | Number (Integer) | `1` |
| `PRL_STATUS_RETURNED` | Number (Integer) | `2` |
| `PRL_STATUS_IN_SCIENTIFIC_REVIEW` | Number (Integer) | `3` |
| `PRL_STATUS_IN_ETHICS_REVIEW` | Number (Integer) | `4` |
| `PRL_STATUS_AWAITING_FINAL_APPROVAL` | Number (Integer) | `5` |
| `PRL_STATUS_APPROVED` | Number (Integer) | `6` |
| `PRL_STATUS_REJECTED` | Number (Integer) | `7` |
| `PRL_STATUS_WITHDRAWN` | Number (Integer) | `8` |

⚠️ If your Data Preview shows different numbers (for example, the loader ran twice), use **your** numbers.

**Teams.** Type = **Group**, then pick the group:

| Name | Type | Value |
|---|---|---|
| `PRL_GROUP_INTAKE_COORDINATORS` | Group | PRL Intake Coordinators |
| `PRL_GROUP_SCIENTIFIC_REVIEWERS` | Group | PRL Scientific Reviewers |
| `PRL_GROUP_ETHICS_CHAIRS` | Group | PRL Ethics Chairs |

---

## 4b. Helper rules (expression rules)

**New → Expression Rule** for each one. Add the rule inputs listed at the top of each code file (name + type), paste the code, then **test it** before saving.

| # | Rule | What it does | Quick test |
|---|---|---|---|
| 1 | [`PRL_GetStatusName`](appian-code/PRL_GetStatusName.sail) | 6 → "Approved" | statusId `6` → `Approved` |
| 2 | [`PRL_FormatRequestNumber`](appian-code/PRL_FormatRequestNumber.sail) | 13 → "PRL-2026-0013" | id `13`, submittedOn `now()` |
| 3 | [`PRL_PrepareNewRequest`](appian-code/PRL_PrepareNewRequest.sail) | Stamps who submitted and when | submitter = you → submittedBy filled in |
| 4 | [`PRL_GetDecisionChoices`](appian-code/PRL_GetDecisionChoices.sail) | Which buttons each reviewer gets | stage `Screening` → Pass / Return for Changes |
| 5 | [`PRL_ApplyDecision`](appian-code/PRL_ApplyDecision.sail) | ⭐ **The routing brain**: picks the new status | see below |
| 6 | [`PRL_BuildReviewDecision`](appian-code/PRL_BuildReviewDecision.sail) | Builds a reviewer's note | — |
| 7 | [`PRL_BuildAuditEvent`](appian-code/PRL_BuildAuditEvent.sail) | Builds an audit sticker | oldStatusId `1`, stage `Screening`, decision `Pass` → oldStatus "Submitted" |

Make them **in this order**, because rule 7 uses rule 1. Rules 3, 5, 6 and 7 have a rule input of type **Record Type → PRL Study Request**.

### Test the routing brain (`PRL_ApplyDecision`)
For `request` in the test area, use a real record:
```
a!queryRecordByIdentifier(recordType!PRL Study Request, 4)
```
(Request 4 is the High-risk "Tolerance Study of Compound PX-14".) Then check the new `statusId` in the result:

| stage | decision | Expected new statusId |
|---|---|---|
| Screening | Pass | 3 (In Scientific Review) |
| Screening | Return for Changes | 2 (Returned) |
| Scientific Review | Recommend | **4 (In Ethics Review)**, because request 4 is High risk |
| Final Approval | Approve | 6 (Approved), and `finalDecisionOn` gets filled in |

Now try request **1** (Low risk) with *Scientific Review / Recommend*. It should be **5** (skips Ethics Review). 🎉 That's your routing logic, tested.

---

## 4c. The reviewer's task form (interface)

1. **New → Interface** → `PRL_ReviewTaskForm`
2. Rule inputs:
   | Name | Type |
   |---|---|
   | `request` | Record Type → PRL Study Request |
   | `stage` | Text |
   | `decision` | Text |
   | `comments` | Text |
   | `actor` | User |
   | `reviewer` | User |
3. Paste [`appian-code/PRL_ReviewTaskForm.sail`](appian-code/PRL_ReviewTaskForm.sail).
4. **Test it:** set `request` to `a!queryRecordByIdentifier(recordType!PRL Study Request, 1)` and `stage` to `Screening`.

**What it does:**
- Shows the request as **read-only** (reviewers can't change the researcher's answers).
- Shows a table of **earlier reviewer notes**, so each reviewer sees what came before.
- The **decision choices change** by stage: Screening gets Pass / Return; Final Approval gets Approve / Reject.
- If the helper picks **Pass**, a **people-picker** appears. It only lists members of PRL Scientific Reviewers. This is how the slip gets **routed to a specific reviewer**.
- **Comments are required** for "bad news" decisions (Return, Do Not Recommend, Reject).
- When you click Submit, it remembers **who** clicked, for the audit history.

### Also: re-paste the Step 3 form
`PRL_StudyRequestForm` got a small update. When a researcher is fixing a returned request, the title says *"Update and resubmit: PRL-…"* and the Cancel button says **"Withdraw request"**. Re-paste [`appian-code/PRL_StudyRequestForm.sail`](appian-code/PRL_StudyRequestForm.sail).

---

## 4d. The helper process: `PRL Save Step` (build this first!)

**New → Process Model** → name `PRL Save Step`. 🔎 The Process Modeler opens, often in a new browser tab.

### Variables
🔎 Open the process model **Properties** (often *File → Properties*, or a gear icon) → **Variables**. Add these:

| Name | Type | Parameter? |
|---|---|---|
| `request` | PRL Study Request (record type) | ✅ |
| `stage` | Text | ✅ |
| `decision` | Text | ✅ |
| `comments` | Text | ✅ |
| `actor` | User | ✅ |
| `reviewer` | User | ✅ |
| `oldStatusId` | Number (Integer) | — |

"Parameter" means the main process can hand this value in.

### Nodes (drag from the palette on the left, connect with arrows)

| # | Node type | Name | Settings |
|---|---|---|---|
| 1 | Start | Start | — |
| 2 | **Script Task** | Remember old status | Data → Outputs → new custom output: expression `pv!request[recordType!PRL Study Request.fields.statusId]`, **Target** `pv!oldStatusId` |
| 3 | **Script Task** | Apply decision | Output expression `rule!PRL_ApplyDecision(request: pv!request, stage: pv!stage, decision: pv!decision, reviewer: pv!reviewer)`, Target `pv!request` |
| 4 | **Write Records** 🔎 *(Smart Services → Data Services)* | Save request | Data → Inputs → **Records** = `pv!request` |
| 5 | **XOR gateway** | Is it a review? | Condition `contains({"Screening", "Scientific Review", "Ethics Review", "Final Approval"}, pv!stage)` → **true** goes to node 6, **else** goes to node 7 |
| 6 | **Write Records** | Save review note | Records = `rule!PRL_BuildReviewDecision(request: pv!request, stage: pv!stage, decision: pv!decision, comments: pv!comments, actor: pv!actor)` |
| 7 | **Write Records** | Save audit sticker | Records = `rule!PRL_BuildAuditEvent(request: pv!request, oldStatusId: pv!oldStatusId, stage: pv!stage, decision: pv!decision, actor: pv!actor)` |
| 8 | End | End | — |

Arrows: 1 → 2 → 3 → 4 → 5 → (6 → 7) or (7) → 8.

**Save & Publish.**

🧒 *Why two script tasks?* The first one writes down the **old** status before the second one changes it. Otherwise the sticker couldn't say "from **Submitted** → to **In Scientific Review**".

---

## 4e. The main process: `PRL Study Request Approval`

**New → Process Model** → `PRL Study Request Approval`.

### Variables
| Name | Type | Parameter? |
|---|---|---|
| `request` | PRL Study Request | ✅ |
| `cancel` | Boolean | — |
| `decision` | Text | — |
| `comments` | Text | — |
| `actor` | User | — |
| `reviewer` | User | — |

### Start form
🔎 Properties → **Process Start Form** → use interface **PRL_StudyRequestForm**. Map `record` → `pv!request` and `cancel` → `pv!cancel`. (Appian may offer to create matching variables. If you already made them, say no.)

### Nodes
Field shortcut used below: **`SR.`** means `recordType!PRL Study Request.fields.`, so `pv!request[SR.statusId]` means `pv!request[recordType!PRL Study Request.fields.statusId]`. Type it out in full in Appian.

| # | Node | Name | Settings |
|---|---|---|---|
| 1 | Start | Start | (the start form above) |
| 2 | XOR | Cancelled? | `a!defaultValue(pv!cancel, false)` → End node **"Cancelled"**; else → 3 |
| 3 | Script Task | Stamp submitter | Output `rule!PRL_PrepareNewRequest(request: pv!request, submitter: pp!initiator)` → `pv!request` |
| 4 | Write Records | Create request | Records = `pv!request`. **Outputs:** save the *Records Updated* result into `pv!request` 🔎 (if Appian complains that it's a list, use the expression `index(ac!RecordsUpdated, 1, null)`). This gives the request its `id`. |
| 5 | Script Task | Add request number | Output `a!update(pv!request, recordType!PRL Study Request.fields.requestNumber, rule!PRL_FormatRequestNumber(id: pv!request[SR.id], submittedOn: pv!request[SR.submittedOn]))` → `pv!request` |
| 6 | **Sub-Process** | Save: Submitted | See *"How to set up each Sub-Process"* below. stage `"Submission"`, decision `"Submit"`, actor `pp!initiator` |
| 7 | **User Input Task** | Screening | Form `PRL_ReviewTaskForm`. **Assign to** `cons!PRL_GROUP_INTAKE_COORDINATORS`. Inputs: request = `pv!request`, stage = `"Screening"`; decision, comments, actor and reviewer: leave **Value empty** and **Save into** `pv!decision`, `pv!comments`, `pv!actor`, `pv!reviewer` |
| 8 | Sub-Process | Save: Screening | stage `"Screening"`, decision `pv!decision`, comments `pv!comments`, actor `pv!actor`, reviewer `pv!reviewer` |
| 9 | XOR | Returned? | `pv!request[SR.statusId] = cons!PRL_STATUS_RETURNED` → 10; else → 13 |
| 10 | User Input Task | Fix and resubmit | Form `PRL_StudyRequestForm`. **Assign to** `pv!request[SR.submittedBy]`. Inputs: record = `pv!request` (save into `pv!request`); cancel = `false` (save into `pv!cancel`) |
| 11 | Sub-Process | Save: Resubmission | stage `"Resubmission"`, decision `if(pv!cancel, "Withdraw", "Resubmit")`, actor `pv!request[SR.submittedBy]` |
| 12 | XOR | Withdrawn? | `pv!cancel` → End node **"Withdrawn"**; else → back to **7** (Screening again) |
| 13 | User Input Task | Scientific Review | Form `PRL_ReviewTaskForm`. **Assign to** `pv!request[SR.assignedReviewer]`. stage = `"Scientific Review"`, outputs like node 7 |
| 14 | Sub-Process | Save: Scientific Review | stage `"Scientific Review"`, decision `pv!decision`, comments `pv!comments`, actor `pv!actor` |
| 15 | XOR | Ethics needed? | `pv!request[SR.statusId] = cons!PRL_STATUS_IN_ETHICS_REVIEW` → 16; else → 18 |
| 16 | User Input Task | Ethics Review | Assign to `cons!PRL_GROUP_ETHICS_CHAIRS`, stage = `"Ethics Review"` |
| 17 | Sub-Process | Save: Ethics Review | stage `"Ethics Review"`, … → then 18 |
| 18 | User Input Task | Final Approval | Assign to `cons!PRL_GROUP_ETHICS_CHAIRS`, stage = `"Final Approval"` |
| 19 | Sub-Process | Save: Final Approval | stage `"Final Approval"`, … |
| 20 | End | Decided | — |

### How to set up each Sub-Process node
🔎 **Setup** tab:
- Process model: **PRL Save Step**
- ✅ **Run synchronously** (so the main process **waits** until saving is done)
- **Input variables:** request = `pv!request`, plus the stage / decision / comments / actor / reviewer values from the table. Leave any not listed empty.
- **Output variables:** child `request` → parent `pv!request`. This brings back the request with its new status.

**Shortcut:** build node 7 + node 8 perfectly, then **copy-paste** them for the other stages and change only the name, the stage text and the assignee.

### Nice-to-haves
- **Task names:** on each User Input Task, set the display name to an expression like `"Screening: " & pv!request[SR.requestNumber]`, so the task list shows *"Screening: PRL-2026-0013"*.
- **Security:** 🔎 process model **Security** → give **PRL Researchers** the *Initiator* role (they can start it) and **PRL Administrators** the *Administrator* role. Do this for **both** process models.

**Save & Publish.**

---

## 4f. Add a "New Study Request" button

🔎 Open the **PRL Study Request** record type → **Record Actions** (or *List Actions*) → add a new action:
- Name: `New Study Request`
- Process model: `PRL Study Request Approval`
- Visible to: PRL Researchers (and Administrators)

Now there's a button on the requests list that opens your form. 🎉

---

## 4g. Test it: run the relay race 5 times

Start each test from the button in 4f, or 🔎 in the Process Modeler use *Debug → Start Process for Debugging*.

**Where are my tasks?** 🔎 In Appian's **Tasks** list (in Tempo, or the site you make in Step 7), or in the debug view by clicking the active node. Tasks assigned to a **group** may need you to **Accept** them first. You're in every group, so you'll get every task.

After each test, look at the **Data Preview** of *Study Request*, *Review Decision* and *Audit Event*.

| Test | Do this | You should see |
|---|---|---|
| **A. Easy yes** | Low risk → Pass (pick yourself as reviewer) → Recommend → Approve | Status **Approved**, number **PRL-…-0013**, **3** notes, **4** stickers |
| **B. Scary study** | **High** risk → Pass → Recommend → *(Ethics Review appears!)* Recommend → Approve | **4** notes, **5** stickers including "In Ethics Review" |
| **C. Fix it, then no** | Low → **Return for Changes** (comment required!) → researcher edits and resubmits → Pass → Do Not Recommend → Reject | Stickers: Submitted → Returned → *Resubmitted* → … → **Rejected** |
| **D. Never mind** | Any → Return for Changes → researcher clicks **Withdraw request** | Status **Withdrawn**, `finalDecisionOn` filled in |
| **E. Cancel** | Open the form → Cancel | **Nothing** saved anywhere |

📸 **Screenshots for the README:**
1. The whole process model (both of them).
2. A review task showing "Earlier reviewer notes".
3. The Audit Event data for test C, showing the whole story of one request.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `a!update` complains about the index | 🔎 Some versions want the field **name as text**: use `"statusId"` instead of `recordType!PRL Study Request.fields.statusId` |
| A task never shows up | Is the assignee empty? Check that `assignedReviewer` was saved (you must pick a reviewer when choosing Pass). Also check you're in the group. |
| Request saved but no stickers | Is the Sub-Process set to **Run synchronously**, and are the inputs mapped? Open the process in **Monitoring** to see which node went red. |
| Status didn't change | Check that the Sub-Process **output** maps child `request` → parent `pv!request` |
| Wrong status numbers | Your Status IDs differ from 1–8. Update the constants in 4a. |
| A node shows a red ❗ in Monitoring | Click it → **View error**. Paste the message to me and I'll help. |

---

## ✅ Step 4 done when
- [ ] 11 new constants (8 statuses + 3 groups)
- [ ] 7 expression rules, with the routing brain tested
- [ ] `PRL_ReviewTaskForm` works; `PRL_StudyRequestForm` re-pasted
- [ ] `PRL Save Step` published
- [ ] `PRL Study Request Approval` published
- [ ] "New Study Request" button on the record list
- [ ] Tests A–E pass
- [ ] Screenshots taken

**What you can now say you did:** "Designed a multi-stage approval workflow in Appian with conditional routing (risk-based ethics review), a return-and-resubmit loop, group-based and user-based task assignment, and a reusable synchronous subprocess that persists every decision and status change to an audit log. All routing logic is centralized in one tested expression rule."

**Next up — Step 5:** show the audit history beautifully on each request's page (a timeline) and make the request "summary view".
