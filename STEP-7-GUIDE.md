# Step 7 — The site (the app's front door) and the dashboard

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

So far you've built lots of rooms: the form, the lists, the pages, the locks. But there's no **front door** and no **hallway signs**. People would have to know secret paths to find anything.

The **site** is the front door, with a **menu of tabs** across the top, like a school website:

| Tab | What it's like |
|---|---|
| 🏠 **Home** | A sticky note: "Here's what's waiting for you today" |
| 📊 **Dashboard** | The scoreboard: how many slips, how many approved, how fast |
| 📄 **Study Requests** | The big folder of slips (you only see the ones your keys open!) |
| ➕ **New Request** | A blank slip to fill in (researchers only) |
| 🔍 **Audit Report** | The full sticker chart for everyone (admins only) |
| 🔐 **Access Check** | "What can I see?" (admins only) |

Different people see **different tabs**. A researcher never sees "Audit Report" in their menu at all.

---

## 7a. The dashboard

### `PRL_KpiTile` (interface): one big-number box
- Rule inputs: `label` (Text), `value` (Text), `caption` (Text)
- Code: [`appian-code/PRL_KpiTile.sail`](appian-code/PRL_KpiTile.sail)
- Reused 4 times on the dashboard (another reusable component!).

### `PRL_Dashboard` (interface)
- No rule inputs.
- Code: [`appian-code/PRL_Dashboard.sail`](appian-code/PRL_Dashboard.sail)

**What's on it:**
| Part | Shows |
|---|---|
| 4 big numbers | Total requests · In progress · Approved · **Average business days to a decision** |
| Bar chart | Requests by **status** |
| Bar chart | Requests by **department** |
| Bar chart | Requests by **risk level** |
| Column chart | **New requests per month** |

**Design choices you can explain in an interview:**
- **No pie charts.** People compare bar lengths much more accurately than pie slices. Bars are sorted **biggest first**, so the ranking is obvious at a glance.
- **One colour** for every chart. Each chart shows one thing (a count), so extra colours would only suggest differences that aren't there. No legend is needed.
- **Numbers on the bars** (data labels), so nobody has to guess from the axis. Hovering shows a tooltip too.
- **The dashboard respects the locks from Step 6.** A researcher sees stats for **their own** requests, and an admin sees everything. There's no extra code; it comes free from record-level security.

With the Step 2½ data (and before your Step 4 tests), as an admin you should see roughly: **12 total · 7 in progress · 3 approved**, and the average business days to a decision.

---

## 7b. The Home page: "What's waiting for me?"

### `PRL_WorkQueue` (interface)
- No rule inputs.
- Code: [`appian-code/PRL_WorkQueue.sail`](appian-code/PRL_WorkQueue.sail)

It builds **one list** based on your roles (using `PRL_GetCurrentUserRoles` from Step 6):

| If you're a… | You see requests that are… |
|---|---|
| Researcher | **yours** and **Returned for Changes** (you need to fix them!) |
| Intake Coordinator | **Submitted** (waiting for screening) |
| Scientific Reviewer | **In Scientific Review** and **assigned to you** |
| Ethics Chair | **In Ethics Review** or **Awaiting Final Approval** |

The request number is a **link** to the request's Summary page from Step 5, and each row shows the coloured status badge. Oldest first, because the oldest has waited longest.

🧒 *Isn't that the same as my tasks?* Almost! The **Tasks inbox** is where you click to *do* the work. The **Home page** shows the bigger picture: everything waiting for your *team*, with status and risk, so you can see what's piling up.

---

## 7c. Build the site

1. **New → Site**
   | Field | Value |
   |---|---|
   | Name | `Pinecone Research Lab` |
   | URL stub 🔎 | `pinecone` |
   | Description | `Study intake and approval (fictional)` |
2. 🔎 **Branding:** pick a header colour (e.g. dark green `#1F4D3A` for "pinecone"), and add a logo if you like. Use **a simple pinecone emoji or icon only**. Don't use any real organization's logo.
3. **Pages.** Add each one in this order:

| # | Page name | Icon 🔎 | Page type | Points to | Who can see it (visibility) |
|---|---|---|---|---|---|
| 1 | Home | home | **Interface** | `rule!PRL_WorkQueue()` | Everyone |
| 2 | Dashboard | chart / bar-chart | **Interface** | `rule!PRL_Dashboard()` | Everyone |
| 3 | Study Requests | file-text | **Record Type** | PRL Study Request | Everyone |
| 4 | New Request | plus | **Action** 🔎 | Process model **PRL Study Request Approval** | `or(rule!PRL_GetCurrentUserRoles().isResearcher, rule!PRL_GetCurrentUserRoles().isAdmin)` |
| 5 | Audit Report | history | **Record Type** | PRL Audit Event | `rule!PRL_GetCurrentUserRoles().isAdmin` |
| 6 | Access Check | lock | **Interface** | `rule!PRL_AccessCheck()` | `rule!PRL_GetCurrentUserRoles().isAdmin` |

4. 🔎 **Tasks:** look in the site's settings for an option to **show tasks** (often a Tasks icon or link in the site header). Turn it on, so people can open their tasks without leaving the site. If you can't find it, people can still use the **Tasks** tab in Appian's built-in Tempo.
5. **Security** (the site object itself): PRL Administrators = Administrator, **PRL All Users = Viewer**.
6. **Save**, then click the **link** to open your site. 🎉

🔎 *If "Page visibility" only accepts groups (not an expression),* pick the group directly: New Request → PRL Researchers + PRL Administrators; Audit Report and Access Check → PRL Administrators.

---

## 7d. Try it

As **you** (in every group):
- [ ] The site opens on **Home** with "Hi …!" and a list of waiting requests
- [ ] Click a request number → it opens the **Summary** page from Step 5
- [ ] **Dashboard**: 4 numbers + 4 charts, all filled in. Hover a bar → tooltip.
- [ ] **Study Requests**: the list with filters from Step 5
- [ ] **New Request**: opens the form from Step 3. Submit one → it appears in Home for Intake Coordinators.
- [ ] **Audit Report** and **Access Check** are visible to you (admin)

As **test users** (if you have them, from Step 6):
- [ ] **ria.researcher**: tabs Home, Dashboard, Study Requests, **New Request**. No Audit Report or Access Check. Dashboard numbers are **only Ria's**.
- [ ] **sam.reviewer**: **no** New Request tab. Home shows only requests **assigned to Sam** in Scientific Review.
- [ ] **ivan.intake**: Home shows **Submitted** requests.
- [ ] **eva.ethics**: Home shows **In Ethics Review** + **Awaiting Final Approval**.

📸 **Screenshots for the README** (your "hero" images):
1. The **Dashboard** (best one to put at the top of your README!)
2. The **Home** page as a reviewer
3. The site **menu** as a researcher vs. as an admin, side by side. This shows off role-based access visually.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| A chart says "invalid field" on status | Pick `statusName` **through the `status` relationship**. Retype `recordType!PRL Study Request.relationships.status.fields.statusName` using the pop-up picker. |
| `a!colorSchemeCustom` error | 🔎 Remove the `colorScheme:` lines; Appian's default colours are fine |
| `showDataLabels` / `showIntervalsWithNoData` error | 🔎 Your version may not have it. Delete that line. |
| Average time shows "—" | No requests have been Approved or Rejected yet. Run a Step 4 test, or check the sample data loaded. |
| `networkdays` error | Use calendar days instead: replace `networkdays(a, b)` with `tointeger(b - a)` and change the caption to "days" |
| Home is empty for everyone | Check the status constants from Step 4a match your Request Status IDs |
| New Request tab missing for a researcher | Step 6e: PRL Researchers need **Initiator** on the process model |

---

## ✅ Step 7 done when
- [ ] `PRL_KpiTile`, `PRL_Dashboard`, `PRL_WorkQueue` exist
- [ ] Site **Pinecone Research Lab** with 6 pages
- [ ] Admin-only pages are hidden from non-admins
- [ ] Tasks reachable from the site (or Tempo)
- [ ] Screenshots taken

**What you can now say you did:** "Built an Appian site with role-aware navigation, a personalized work queue, and a KPI dashboard (record-powered charts and an average-business-days-to-decision metric) that automatically respects record-level security."

**Next up — Step 8:** the full test run. One script that walks every role through every path, with a results table you can put in your README.
