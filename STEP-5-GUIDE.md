# Step 5 — Each request's own page (summary, progress bar, history timeline)

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

Every permission slip gets its **own page**, like a report card:

- At the top, a **coloured badge**: 🟢 APPROVED, 🔴 REJECTED, 🟠 RETURNED, 🔵 still being checked, ⚪ WITHDRAWN.
- A **progress bar**, like a board game, showing which square the slip is on: *Screening → Science → (Ethics) → Final → Decided*.
- All the **details** the researcher wrote.
- Every grown-up's **note**.
- A second tab: the **sticker chart**, a timeline of *everything* that ever happened to this slip, with who did it and when.

We also make the **list of all slips** easy to search and filter, and an **audit report** that a boss can download to Excel.

In Appian, a record's pages are called **record views**. The list is the **record list**.

---

## 5a. Two small reusable pieces

### `PRL_GetUserName` (expression rule)
Turns a user into "Ria Researcher" instead of `ria.researcher`.
- Rule input: `user` (User)
- Code: [`appian-code/PRL_GetUserName.sail`](appian-code/PRL_GetUserName.sail)
- Test: user = `loggedInUser()` → your name

### `PRL_StatusTag` (interface)
The coloured status badge. You'll reuse it on the request page and later on the dashboard.
- Rule input: `statusId` (Number (Integer))
- Code: [`appian-code/PRL_StatusTag.sail`](appian-code/PRL_StatusTag.sail)
- Test: statusId `6` → green **APPROVED**; `7` → red **REJECTED**; `3` → blue **IN SCIENTIFIC REVIEW**

🧒 *Why make the badge separately?* Build it once and use it everywhere. Change a colour once, and every screen updates. Appian people call this a **reusable component**.

---

## 5b. The Summary page — `PRL_StudyRequestSummary` (interface)

- Rule input: `record` (Record Type → PRL Study Request)
- Code: [`appian-code/PRL_StudyRequestSummary.sail`](appian-code/PRL_StudyRequestSummary.sail)
- Test with: `a!queryRecordByIdentifier(recordType!PRL Study Request, 4)` (the High-risk one)

**What's on it:**
| Part | What it shows |
|---|---|
| Top line | Status badge · request number · submitted date and by whom · chosen scientific reviewer |
| Orange box | Only when the request was **Returned for Changes** |
| Progress bar | Steps depend on risk: High risk shows **5** steps (with Ethics Review), others show **4** |
| Study details | Everything the researcher entered, read-only |
| Reviewer notes | Every decision, with comments, who and when |

**Try these test records:**
| Record | Expect |
|---|---|
| `1` (Low, Approved) | Green badge, progress bar on **Decided**, 3 notes |
| `4` (High, In Ethics Review) | Blue badge, **5-step** bar on **Ethics Review** |
| `7` (High, Returned) | Orange badge **and** the orange warning box |
| `6` (Submitted) | Bar on step 1, "No reviewer notes yet." |

---

## 5c. The History tab — `PRL_StudyRequestHistory` (interface)

- Rule input: `record` (Record Type → PRL Study Request)
- Code: [`appian-code/PRL_StudyRequestHistory.sail`](appian-code/PRL_StudyRequestHistory.sail)
- Test with request `1` or `8`

Each sticker is a **card** with:
- an **icon**: ✈️ submitted, 🔁 resubmitted, ✅ approved, ❌ rejected, ↩️ returned, 🚫 withdrawn, ➡️ moved on
- **what happened**, plus *old status → new status*
- the details
- **who** and **when**, in small grey text

There's an **Oldest first / Newest first** switch at the top.

🧒 *Why can't anyone edit the stickers?* Nothing in the app ever **changes** an Audit Event. The process only **adds** new ones. That's what makes it a trustworthy history. (In Step 6 we'll lock it down so only admins can even *see* the raw list.)

---

## 5d. Plug the pages into the record type

Open the **PRL Study Request** record type.

### Record views
🔎 Find **Views** (sometimes *Record Views*):
| View | Name | Interface expression |
|---|---|---|
| Summary *(already there, so edit it)* | Summary | `rule!PRL_StudyRequestSummary(record: rv!record)` |
| **+ New view** | History | `rule!PRL_StudyRequestHistory(record: rv!record)` |

🔎 **Record title / header:** set the title to
```
rv!record[recordType!PRL Study Request.fields.requestNumber] & ": " & rv!record[recordType!PRL Study Request.fields.studyTitle]
```
Now the top of each page says *"PRL-2026-0004: Tolerance Study of Compound PX-14"*.

### The record list (the list of all slips)
🔎 Find **List** (sometimes *Record List*):
1. **Columns.** Remove the auto-made ones you don't need, then add:
   | Column | Field |
   |---|---|
   | Request # | requestNumber (make it the **link** to the record) |
   | Title | studyTitle |
   | Department | department |
   | Risk | riskLevel |
   | Status | **status → statusName** (pick it through the `status` relationship) |
   | Submitted | submittedOn |
   | Submitted by | submittedBy |
2. **Default sort:** submittedOn, **newest first**.
3. **User filters** (the dropdowns above the list):
   - **Status**, using the related statusName
   - **Department**
   - **Risk level**
4. 🔎 Turn on **search** for requestNumber and studyTitle.

---

## 5e. The audit report (bonus, and great for your resume)

Open the **PRL Audit Event** record type → **List**:
1. Columns: **Request #** (through the `studyRequest` relationship → requestNumber), eventType, oldStatus, newStatus, eventDetails, performedBy, performedOn.
2. Default sort: performedOn, **newest first**.
3. User filters: **eventType**, and a **date range** on performedOn 🔎 (if your version offers it).
4. 🔎 Turn on **Export to Excel**.

Now an admin can answer *"show me every decision made in October"* and download it. That's a **compliance report**. In Step 6, only admins will be allowed to see this list.

---

## 5f. Try it

- [ ] Open the PRL Study Request list. You see 12 or more requests, newest first, with a Status column.
- [ ] Filter **Status = Approved** → 3 or more show (requests 1, 2, 12 plus your test A/B)
- [ ] Filter **Risk = High** → the High-risk ones only
- [ ] Search "sleep" → 2 results
- [ ] Click a request → **Summary** with badge, progress bar, details and notes
- [ ] Click the **History** tab → timeline cards. Flip Oldest/Newest.
- [ ] Open the request you made in Step 4 test C: the history shows **Returned → Resubmitted → … → Rejected**
- [ ] Audit Event list → Export to Excel works

📸 **Screenshots for the README** (these are the "wow" ones):
1. A request's **Summary** page with the progress bar
2. The **History** timeline for the "returned then rejected" request
3. The record **list** with filters
4. The Excel audit export, opened

---

## Troubleshooting

| Problem | Fix |
|---|---|
| An icon name is rejected (e.g. `"paper-plane"`) | 🔎 Open the icon picker in the interface designer and choose any similar icon, then put its name in the code |
| `a!milestoneField` error | 🔎 Check the parameter names in the designer's help panel; older versions may want `steps` and `active` only |
| Status column is empty in the list | Pick the field **through the relationship** (status → statusName), not the plain statusId |
| Summary is blank in the record view | The view expression must pass `rv!record`, exactly: `rule!PRL_StudyRequestSummary(record: rv!record)` |
| A red box saying "record type field not found" | A field name doesn't match Step 2 exactly. Retype it using the pop-up picker. |

---

## ✅ Step 5 done when
- [ ] `PRL_GetUserName` and `PRL_StatusTag` exist
- [ ] Summary view shows the badge, progress, details and notes
- [ ] History view shows the timeline
- [ ] Record title shows "PRL-…: title"
- [ ] Record list has the columns, filters and search
- [ ] Audit Event list with Excel export
- [ ] Screenshots taken

**What you can now say you did:** "Built record views in Appian with a reusable status component, a risk-aware milestone progress tracker, and an immutable audit timeline. Configured a filterable, searchable record list and an exportable audit report for compliance review."

**Next up — Step 6:** the locks 🔐. Researchers see only their own requests, reviewers see the ones they review, and only admins see the audit report.
