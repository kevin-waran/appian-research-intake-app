# Step 6 — The locks 🔐 (role-based access)

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

Everybody gets a **key ring**. The keys depend on your **team shirt** (your group):

| Who | What their keys open |
|---|---|
| 🧑‍🔬 **Researcher** | Only **their own** slips, and the stickers and notes on them |
| 🕵️ **Scientific Reviewer** | Only the slips **handed to them** |
| 📋 **Intake Coordinator** | All slips, because they check every new one |
| ⚖️ **Ethics Chair** | All slips, because they make the final call |
| 👑 **Administrator** | Everything, including building and fixing the app |

There are **two kinds of locks**:
1. **Door locks:** who can walk into a room at all. Can you see the "Study Requests" list? Can you press the "New Study Request" button? Appian calls this **object security**.
2. **Drawer locks:** once you're in the room, which slips can you pull out of the drawer? Appian calls this **record-level security**. It's the important one.

And one more rule: **no back doors**. Nobody gets an "Edit" button that skips the approval process. You can't sneak in and change your slip to "Approved", and nobody can peel a sticker off the chart.

---

## The security matrix (put this in your README!)

| Can they… | Researcher | Sci. Reviewer | Intake Coord. | Ethics Chair | Admin |
|---|:-:|:-:|:-:|:-:|:-:|
| Submit a new request | ✅ | — | — | — | ✅ |
| See study requests | Own only | Assigned only | All | All | All |
| See reviewer notes & history | Own requests | Assigned requests | All | All | All |
| Screen requests (task) | — | — | ✅ | — | — |
| Scientific review (task) | — | When chosen | — | — | — |
| Ethics review / final approval (task) | — | — | — | ✅ | — |
| Fix & resubmit a returned request | Own only | — | — | — | — |
| Edit a request directly / change status | ❌ | ❌ | ❌ | ❌ | ❌ *(only via the process)* |
| Edit or delete audit history | ❌ | ❌ | ❌ | ❌ | ❌ |
| Change the app's design | — | — | — | — | ✅ |

---

## 6a. Two more constants, one rule, one test page

**Constants** (Type = **Group**):
| Name | Value |
|---|---|
| `PRL_GROUP_ADMINISTRATORS` | PRL Administrators |
| `PRL_GROUP_RESEARCHERS` | PRL Researchers |

**Expression rule `PRL_GetCurrentUserRoles`** (no rule inputs). Code: [`appian-code/PRL_GetCurrentUserRoles.sail`](appian-code/PRL_GetCurrentUserRoles.sail)
- It answers "which keys do I have?", e.g. `rule!PRL_GetCurrentUserRoles().isAdmin` → true or false.
- We'll use it in Step 7 to show admin-only pages and buttons.

**Interface `PRL_AccessCheck`** (no rule inputs). Code: [`appian-code/PRL_AccessCheck.sail`](appian-code/PRL_AccessCheck.sail)
- It's a **test page**. It shows who you're logged in as, your PRL roles, and **how many** requests, notes and audit events the locks let you see.
- Right now (you're in every group), it should say **12+ / 20+ / 33+**.

---

## 6b. Door locks: object security

🔎 In your application, look for **Security Summary** (often under the application's settings/gear menu). It lists every object and who can use it, and lets you fix many at once.

Set these:
| Object(s) | PRL Administrators | PRL All Users |
|---|---|---|
| The **application** itself | Administrator | Viewer |
| All **record types** (Study Request, Review Decision, Audit Event, Request Status) | Administrator | **Viewer** |
| All **interfaces** and **expression rules** | Administrator | Viewer |
| All **constants** | Administrator | Viewer |
| All **groups** | Administrator | *(leave default)* |
| Process model **PRL Study Request Approval** | Administrator | — *(see 6e)* |
| Process model **PRL Save Step** | Administrator | **Initiator** |

🧒 *Why can everyone "view" the record types?* Viewer only opens the **door** to the room. What they can actually see inside is decided by the **drawer locks** in 6c. A researcher who opens the room finds only their own slips.

---

## 6c. Drawer locks: record-level security ⭐

🔎 Open each record type → **Record-Level Security** (often on the *Security* page or in the data-sync settings) → **Add rule**. Each rule says **who** (a group) can see **which records** (all, or records matching a condition such as "this field is the current user").

People in several groups get **all** the rules added together. An Ethics Chair who's also a Researcher sees everything.

### PRL Study Request
| Rule | Who | Which records |
|---|---|---|
| 1 | PRL Administrators, PRL Intake Coordinators, PRL Ethics Chairs | **All records** |
| 2 | PRL Scientific Reviewers | **assignedReviewer** = *current user* |
| 3 | PRL Researchers | **submittedBy** = *current user* |

### PRL Review Decision *and* PRL Audit Event
Same idea, but the condition looks **through the relationship** to the request (🔎 pick the field via `studyRequest →`):
| Rule | Who | Which records |
|---|---|---|
| 1 | PRL Administrators, PRL Intake Coordinators, PRL Ethics Chairs | **All records** |
| 2 | PRL Scientific Reviewers | **studyRequest → assignedReviewer** = *current user* |
| 3 | PRL Researchers | **studyRequest → submittedBy** = *current user* |

### PRL Request Status
No rules needed. Everyone can see the list of status names.

🔎 **If your version can't use related-record fields in a rule,** set Review Decision and Audit Event to **All records** for Administrators, Coordinators and Chairs only. Researchers and reviewers will then see an empty History tab, which is safe but less friendly. Note it in your README as a known limitation; interviewers like honesty about trade-offs.

🧒 *Why is this the important lock?* The Summary page, History tab, record lists, Excel export and even `PRL_AccessCheck` all **ask the drawer**, and the drawer only hands out the slips you're allowed. You don't have to remember to hide things on every screen; the data itself is locked.

---

## 6d. No back doors

In Step 2, Appian may have created **record actions** (like *Create* or *Update*) for you. They'd let someone edit a record **without** going through the approval process. Remove them:

| Record type | Keep | Delete |
|---|---|---|
| PRL Study Request | **New Study Request** (from Step 4f) | Any auto-made *Update/Edit/Delete* action |
| PRL Review Decision | — | **All** actions |
| PRL Audit Event | — | **All** actions |
| PRL Request Status | — | **All** actions (only admins change statuses, in the designer) |

Also check the old **loader** from Step 2½: open `PRL_DataLoader` and set its security to **PRL Administrators only**, or delete it once your data is loaded.

---

## 6e. Who can press the buttons (process & action security)

| Thing | Setting |
|---|---|
| **PRL Study Request Approval** process model | PRL Researchers = **Initiator**, PRL Administrators = Administrator |
| **"New Study Request"** record action | 🔎 Visibility expression: `or(rule!PRL_GetCurrentUserRoles().isResearcher, rule!PRL_GetCurrentUserRoles().isAdmin)` |
| **Tasks** | Already locked in Step 4: each task is assigned to a group or to one person, so only they get it |

---

## 6f. Test the locks

You need **test people** for this. A lock you can only test with the master key isn't really tested!

### Option 1 (best): test users
🔎 If your Community Edition lets you add users (Admin Console → Users), use the four from Step 1c, plus one more:

| Username | Group | Why |
|---|---|---|
| `rob.researcher` *(new)* | PRL Researchers **only** | A **second** researcher. Ria must not see Rob's slips. |

Then:
1. **Remove yourself** from PRL Researchers, Intake Coordinators, Scientific Reviewers and Ethics Chairs. Keep only **PRL Administrators**. (You can add yourself back later.)
2. Log in as **rob.researcher** → submit one new request.
3. Log in as each person and open the **PRL_AccessCheck** page (🔎 for now, via the interface designer preview or a Step 7 site page).

**Expected numbers** (if your loader used the test users, as in Step 2½, and before your Step 4 test runs):
| Logged in as | Requests | Reviewer notes | Audit events | Can see Rob's request? |
|---|:-:|:-:|:-:|:-:|
| ria.researcher | 12 | 20 | 33 | ❌ |
| rob.researcher | **1** | 0 | 1 | ✅ |
| sam.reviewer | **9** | **19** | **29** | ❌ (not assigned yet) |
| ivan.intake | 13 | 20 | 34 | ✅ |
| eva.ethics | 13 | 20 | 34 | ✅ |
| a user in **no** PRL group | 0 | 0 | 0 | ❌ |

(Each Step 4 test run adds more. What matters is the **pattern**: Ria and Rob never see each other's slips, and Sam only sees slips assigned to Sam.)

4. As **ivan.intake**, screen Rob's request: **Pass** and pick **sam.reviewer**. Now Sam's count goes up by 1. 🎉 The drawer lock follows the routing!

### Option 2: no test users allowed
🔎 Some Appian versions let you **preview record-level security as another user** from the record type's security page. Use that if you see it.

If not, you can still **show the design**: screenshot your rules from 6c and explain them. Be honest in your README: *"Tested as administrator; role tests limited by Community Edition user limits."* Hiring managers respect that.

⚠️ If you're a **system administrator** in your Community Edition, Appian may show you everything no matter what the rules say. That's why testing as a normal user matters.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| A researcher sees **0** requests | Check rule 3 uses **submittedBy** and they're in **PRL Researchers** |
| A reviewer can't open their task's request details | Their name must be in **assignedReviewer**. Pick them in the Screening task (Step 4). |
| History tab empty for researchers | Your Review Decision / Audit Event rules aren't using the relationship. See the 🔎 note in 6c. |
| Researcher can't see the "New Study Request" button | Process model security: PRL Researchers needs **Initiator** |
| Everything vanished for **you** | You removed yourself from groups: you should still be in **PRL Administrators**, which has the **All records** rule |
| `a!isUserMemberOfGroup` errors | Check the group constants point to the right groups |

---

## ✅ Step 6 done when
- [ ] 2 new group constants, `PRL_GetCurrentUserRoles`, `PRL_AccessCheck`
- [ ] Security Summary cleaned up (6b)
- [ ] Record-level security on Study Request, Review Decision and Audit Event (6c)
- [ ] Back-door actions removed; loader locked or deleted (6d)
- [ ] Process & action security set (6e)
- [ ] Locks tested (6f), or the limitation is written down honestly
- [ ] 📸 Screenshots: the record-level security rules, and `PRL_AccessCheck` for 2 different users side by side

**What you can now say you did:** "Implemented role-based access in Appian with five security groups, record-level security on all record types (including rules through related records), least-privilege object and process security, and no direct-edit paths, so every status change goes through the audited workflow. Verified with a per-user access-check page."

**Next up — Step 7:** a proper **site** (the app's menu): My Requests, My Tasks, a dashboard with charts, and an admin-only Audit page.
