# Pinecone Research Lab — Study Intake App
## Steps 1 & 2: The app's home, the teams, and the folders

> Everything here is made up: Pinecone Research Lab, the people and the studies are not real.
> Cost: $0. You only need a free Appian Community Edition account.

**Heads up:** Appian changes its screens a little with each version. If a button name here doesn't match what you see exactly, look for the closest one. Places where your screen may differ are marked 🔎.

---

## 🧒 The 5-year-old version

- **Step 1** = build the clubhouse and make the team shirts. The clubhouse is the **application**. The shirt colours are the **groups**: Researchers, Coordinators, Reviewers, Chairs.
- **Step 2** = make the filing cabinet drawers. Each drawer is a **record type**:
  - 🗂️ **Request Status**: a tiny drawer of name tags ("Submitted", "Approved", …)
  - 📄 **Study Request**: the permission slips themselves
  - ✅ **Review Decision**: each grown-up's "yes / no / fix it" note
  - 📝 **Audit Event**: the sticker chart of who did what, and when
- **Step 2½** = put pretend slips in the drawers, so there's something to look at.

**Why a separate sticker chart?** The permission slip only shows what's true *now* ("Approved"). The sticker chart remembers *every* step, and nobody erases stickers.

---

## Before you start

1. Sign up for free at **community.appian.com** and open your Community Edition environment.
2. 🔎 **Important tip from other users:** when you first log in, Appian may ask you a few survey questions and offer to **create your own workspace**. Do that instead of jumping straight into *Appian Designer*. Some people found that the "make data from scratch" option only showed up after they finished the survey. If you can't create a record type "from scratch" in Step 2, this is the first thing to check.
3. Open **Appian Designer**. It's the "builder" screen where you make things.

---

## Step 1 — The clubhouse (application) and team shirts (groups)

### 1a. Create the application
1. In Appian Designer, click **New Application**.
2. Fill in:
   | Field | Type this |
   |---|---|
   | Name | `PRL Study Intake` |
   | Prefix | `PRL` (Appian sticks this at the front of object names, so all your stuff is easy to find) |
   | Description | `Fictional research study intake and approval app for Pinecone Research Lab (portfolio project).` |
3. Click **Create**.
4. 🔎 Appian usually creates some starter things for you, often a **PRL Administrators** group, a **PRL Users** (or **PRL All Users**) group, and some folders. **Keep them.** If it asks who should have access to the app, choose the PRL Administrators group as administrator.

### 1b. Create the team groups
Click **New → Group** once for each row below.

| Group name | Description | Parent group |
|---|---|---|
| `PRL All Users` *(skip if Appian already made "PRL Users". Then use that as the parent)* | Everyone who uses the app | *(none)* |
| `PRL Researchers` | Scientists who submit study requests | PRL All Users |
| `PRL Intake Coordinators` | Check new requests are complete | PRL All Users |
| `PRL Scientific Reviewers` | Judge the science | PRL All Users |
| `PRL Ethics Chairs` | Ethics review and final yes/no | PRL All Users |
| `PRL Administrators` *(probably already exists)* | Can see and fix everything | *(none)* |

🔎 If Appian asks for a **group type**, choose **Custom**. If it asks for **visibility**, choose **Public**.

**Then:** add **yourself** to *PRL Administrators* **and** to every role group, so you can test every part.

### 1c. (Optional) Pretend people
🔎 If your Community Edition lets you add users (look in the **Admin Console → Users**), create these test users and put each in their group:

| Username | Pretend name | Group |
|---|---|---|
| `ria.researcher` | Ria Researcher | PRL Researchers |
| `ivan.intake` | Ivan Intake | PRL Intake Coordinators |
| `sam.reviewer` | Sam Reviewer | PRL Scientific Reviewers |
| `eva.ethics` | Eva Ethics | PRL Ethics Chairs |

**If you can't add users, that's okay.** You'll play every role yourself (that's why you joined every group in 1b). We'll deal with it again at testing time.

✅ **Step 1 done when:** the application exists and you can see your PRL groups in it.

---

## Step 2 — The drawers (record types)

### How to make each one
1. Inside your application, click **New → Record Type**.
2. Type the **name** from the tables below.
3. 🔎 When Appian asks where the data lives, choose the option that lets **Appian create a new table for you** (it may say *Create from scratch*, *Build a new data model*, or *Appian / Cloud Database*). This is called **codeless data modeling**: you list the fields, and Appian builds the database table. In Community Edition the database is a free built-in MariaDB, so there's nothing to install.
4. Appian adds an **`id`** field for you (the record's unique number, which counts up 1, 2, 3…). Keep it.
5. Add each field from the table. Use **exactly** these field names (capital letters too), because the fake-data loader in Step 2½ looks for these names.
6. 🔎 If Appian offers to add **common fields** (createdBy, createdOn, modifiedBy, modifiedOn), say **yes**. They're free extra audit info.
7. 🔎 If Appian asks about **record actions** ("Create / Update"), you can say yes. We'll replace them with our own form in Step 3 anyway.
8. Save / publish. Appian creates the table.

**Make them in this order** (the order matters because later drawers point at earlier ones):

### ① `PRL Request Status` — the name-tag drawer
| Field | Type | Notes |
|---|---|---|
| id | Number (Integer) | Primary key. Appian makes it. |
| statusName | Text | e.g. "Submitted" |
| sortOrder | Number (Integer) | Puts statuses in the right order on screens |
| isClosed | Boolean | true = finished (Approved / Rejected / Withdrawn) |

*Why a separate drawer for statuses instead of just typing them?* Then nobody can misspell "Aproved", and later you can rename a status in one place.

### ② `PRL Study Request` — the permission slips
| Field | Type | Notes |
|---|---|---|
| id | Number (Integer) | Primary key |
| requestNumber | Text | e.g. PRL-2026-0001 |
| studyTitle | Text | |
| studySummary | Text | 🔎 If you can set a length, make it **4000** |
| department | Text | Cardiology, Neurology, Oncology, Pediatrics, Public Health, Sports Medicine |
| studyType | Text | Survey, Observational, Clinical Trial, Data-Only Review |
| riskLevel | Text | Low, Medium, High *(High = extra ethics step later!)* |
| participantCount | Number (Integer) | |
| involvesMinors | Boolean | Kids in the study? |
| usesPersonalData | Boolean | |
| fundingSource | Text | Internal, Government Grant, Foundation, Industry Sponsor |
| estimatedBudget | Number (Decimal) | |
| proposedStartDate | Date | |
| proposedEndDate | Date | |
| statusId | Number (Integer) | Links to Request Status (see relationships) |
| submittedBy | User | |
| submittedOn | Date and Time | |
| assignedReviewer | User | Empty until a reviewer is picked |
| finalDecisionOn | Date and Time | Empty until approved/rejected/withdrawn |

### ③ `PRL Review Decision` — the grown-ups' notes
| Field | Type | Notes |
|---|---|---|
| id | Number (Integer) | Primary key |
| studyRequestId | Number (Integer) | Which slip this note is about |
| reviewStage | Text | Screening, Scientific Review, Ethics Review, Final Approval |
| decision | Text | Pass, Return for Changes, Recommend, Do Not Recommend, Approve, Reject |
| comments | Text | 🔎 Length **4000** if you can |
| decidedBy | User | |
| decidedOn | Date and Time | |

### ④ `PRL Audit Event` — the sticker chart
| Field | Type | Notes |
|---|---|---|
| id | Number (Integer) | Primary key |
| studyRequestId | Number (Integer) | Which slip |
| eventType | Text | Submitted, Decision Recorded, Assigned, Withdrawn, … |
| oldStatus | Text | Status **before** |
| newStatus | Text | Status **after** |
| eventDetails | Text | 🔎 Length **4000** if you can |
| performedBy | User | |
| performedOn | Date and Time | |

*Why are oldStatus/newStatus plain text here, not links?* A sticker is a snapshot. If someone renames a status next year, old stickers should still say what they said that day. Real audit logs work this way.

### Connect the drawers (relationships)
Open a record type → find the **Relationships** area → **Add Relationship**. 🔎 Appian may ask you to pick the "common field" that links the two. Pick the fields below. If Appian makes a new linking field for you instead, **rename it to the name below** (or tell me the name it chose and I'll update the loader).

| On record type | Relationship name | Type | Points to | Linking field |
|---|---|---|---|---|
| PRL Study Request | `status` | Many-to-one | PRL Request Status | statusId → id |
| PRL Study Request | `reviewDecisions` | One-to-many | PRL Review Decision | id → studyRequestId |
| PRL Study Request | `auditEvents` | One-to-many | PRL Audit Event | id → studyRequestId |
| PRL Review Decision | `studyRequest` | Many-to-one | PRL Study Request | studyRequestId → id |
| PRL Audit Event | `studyRequest` | Many-to-one | PRL Study Request | studyRequestId → id |

🧒 **Many-to-one** = lots of slips can share one name tag ("Approved"). **One-to-many** = one slip can have lots of notes and stickers.

🔎 Appian may offer to add the matching relationship on the other record type automatically. Say **yes**. It saves you a row from the table.

✅ **Step 2 done when:** all 4 record types exist with the fields above, and Study Request shows 3 relationships.

---

## Step 2½ — Put pretend slips in the drawers

You'll paste a small "loader" screen into Appian and click 4 buttons. That loads:
- 8 statuses
- 12 fake study requests (every status is used at least once)
- 20 review decisions
- 33 audit events (the full sticker history of every request)

1. **New → Interface** → name it `PRL_DataLoader`.
2. Switch to the **expression / code view** (🔎 a toggle near the top, sometimes shown as `</>` or "Expression Mode").
3. Delete what's there and paste **everything** from `appian-code/PRL_DataLoader.sail`.
4. 🔎 If any `recordType!PRL …` text shows **red**, Appian didn't recognise it. Delete that part, type `recordType!`, and pick the record type or field from the list that pops up. This usually happens when a name doesn't exactly match the Step 2 tables.
5. In the preview, click **1 → 2 → 3 → 4**, **once each**, in order.
6. Open each record type's **Data Preview** / list to see the data. 🎉

⚠️ **Click each button only once, on empty drawers.** The data uses ID numbers (status 6 = "Approved", request 1 = "Sleep Habits…"). Those only line up if the drawers started empty. If something goes wrong, empty the tables and start again (or ask me how).

**Who are the pretend people?** To keep it simple, every "who did it" field is **you**. If you created the test users in 1c, change the top of the loader **before clicking** to:
```
local!who: a!map(
  researcher: touser("ria.researcher"),
  coordinator: touser("ivan.intake"),
  reviewer: touser("sam.reviewer"),
  chair: touser("eva.ethics")
),
```

The same data is also in plain spreadsheets in `sample-data/` (open with Excel or Google Sheets), so you can read it easily and use it in your README.

---

## Done-checklist for Steps 1–2
- [ ] Application **PRL Study Intake** exists
- [ ] Groups: All Users, Researchers, Intake Coordinators, Scientific Reviewers, Ethics Chairs, Administrators
- [ ] You're in every group
- [ ] 4 record types with the exact field names
- [ ] 5 relationships
- [ ] Loader ran: 8 / 12 / 20 / 33 records
- [ ] 📸 Screenshot the data model / relationship diagram (🔎 Appian has a "Data Model" or relationships view). It's great for your README!

**Next up — Step 3:** the request form (the permission slip itself), with dropdowns and "you forgot this" checks.
