# Step 3 — The request form (the permission slip)

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

A good permission slip:
- has **boxes to fill in** (study name, how many people, start date…)
- gives you **choices to tick** instead of letting you write anything ("Department: Cardiology / Neurology / …")
- **won't let you hand it in** if you forgot something or wrote something silly ("the trip ends before it starts!")
- **tells you what happens next** ("the teacher reads it, then the principal signs it")

That's this step. We make 3 kinds of things:

| Thing | Appian name | Like… |
|---|---|---|
| The lists of choices | **Constants** | The printed choices on the slip |
| A tiny "what happens next" helper | **Expression rule** | A mini calculator |
| The form itself | **Interface** | The slip |

The form **doesn't save anything by itself yet**. In Step 4 we hook it to the approval flowchart, and *that* saves it. Today we just make sure it looks right and catches mistakes.

---

## 3a. Make the choice lists (constants)

In your application: **New → Constant**, once for each row.

| Name | Type | Multiple values? | Value |
|---|---|---|---|
| `PRL_DEPARTMENTS` | Text | ✅ Yes | Cardiology, Neurology, Oncology, Pediatrics, Public Health, Sports Medicine |
| `PRL_STUDY_TYPES` | Text | ✅ Yes | Survey, Observational, Clinical Trial, Data-Only Review |
| `PRL_RISK_LEVELS` | Text | ✅ Yes | Low, Medium, High |
| `PRL_FUNDING_SOURCES` | Text | ✅ Yes | Internal, Government Grant, Foundation, Industry Sponsor |
| `PRL_MIN_LEAD_DAYS` | Number (Integer) | No | `14` |
| `PRL_SUMMARY_MIN_LENGTH` | Number (Integer) | No | `50` |

🔎 **How to type a list:** Appian's constant box may want **one value per line**, **values separated by semicolons**, or an **expression**. If it wants an expression, paste it in this form:
```
{"Cardiology", "Neurology", "Oncology", "Pediatrics", "Public Health", "Sports Medicine"}
```

⚠️ Spell the values **exactly** like the table. The fake data from Step 2½ uses these exact words. "Clinical Trial" ≠ "Clinical trial".

*Why constants instead of typing choices into the form?* Change it in one place and every screen updates. Hiring managers like seeing this.

---

## 3b. Make the "what happens next" helper (expression rule)

1. **New → Expression Rule** → name: `PRL_GetApprovalRoute`
2. Add a **rule input**: name `riskLevel`, type **Text**.
3. Paste the code from [`appian-code/PRL_GetApprovalRoute.sail`](appian-code/PRL_GetApprovalRoute.sail).
4. **Test it** (🔎 there's a *Test Rule* / test-inputs area):
   - riskLevel = `High` → 4 steps, including **Ethics Review**
   - riskLevel = `Low` → 3 steps, no Ethics Review
5. Save.

🧒 It's a tiny machine: put in a risk level, and out comes the list of grown-ups who must say yes. We'll reuse the same machine in Step 4 to decide where the slip goes.

---

## 3c. Make the form (interface)

1. **New → Interface** → name: `PRL_StudyRequestForm`
2. 🔎 Open the **Rule Inputs** panel and add:
   | Name | Type |
   |---|---|
   | `record` | **Record Type → PRL Study Request** |
   | `cancel` | Boolean |
3. Switch to the **expression / code view** and replace everything with the code from [`appian-code/PRL_StudyRequestForm.sail`](appian-code/PRL_StudyRequestForm.sail).
4. Save.

**If something turns red:**
| You see | Do this |
|---|---|
| `recordType!PRL Study Request…` is red | Delete that bit, type `recordType!` and pick from the pop-up list. Usually a field name doesn't exactly match Step 2. |
| `cons!PRL_…` is red | That constant's name is spelled differently. Fix the constant or the code. |
| `rule!PRL_GetApprovalRoute` is red | Finish 3b first. |
| Error about `placeholder` | 🔎 Older Appian versions call it `placeholderLabel`. Rename those 3 words. |
| Error about the card `style: "INFO"` | Change it to `style: "STANDARD"`. |

### What's on the form
| Section | Fields | Rules it checks |
|---|---|---|
| 1. About the study | Title, summary, department, study type, funding, budget | Summary ≥ 50 characters; budget not negative |
| 2. Participants & risk | Participant count, under-18s?, personal data?, risk level | 1–100,000 people; **under-18s can't be Low risk**; **clinical trials can't be Low risk** |
| 2. (live box) | "What happens after you submit" | Changes as you pick the risk level |
| 3. Timeline | Start date, end date | Start ≥ 14 days from today; end after start |
| 4. Confirm | "I confirm…" tick box | Must be ticked |

**What's *not* on the form:** status, request number, who submitted it and when, and the assigned reviewer. The **process** fills these in automatically in Step 4. A researcher shouldn't be able to type "Approved" on their own slip! 😄

---

## 3d. Try to break it (testing)

Use the live preview on the interface screen. Do each test, then tick the box:

- [ ] Click **Submit** with everything empty → red "required" messages appear
- [ ] Type a 10-character summary → "Please write at least 50 characters (you have 10)"
- [ ] Participants = `0` → "Must be at least 1"
- [ ] Under-18s = **Yes**, Risk = **Low** → "can't be Low risk"
- [ ] Study type = **Clinical Trial**, Risk = **Low** → "Clinical trials can't be Low risk"
- [ ] Risk = **High** → the blue box shows **4 steps**, including Ethics Review
- [ ] Risk = **Medium** → the blue box shows **3 steps**
- [ ] Start date = tomorrow → "Start date must be on or after …"
- [ ] End date before start date → "End date must be after the start date"
- [ ] Budget = `-5` → "Budget can't be negative"
- [ ] Fill everything in properly → **no** red messages
- [ ] **Cancel** works even when the form is empty (it skips the checks)

📸 **Screenshots for your README:**
1. The full form, filled in nicely, with a High-risk request showing 4 steps.
2. The form showing 2–3 red validation messages. This shows off your business rules.

Save them in the repo's `screenshots/` folder, e.g. `screenshots/step3-form.png`.

---

## ✅ Step 3 done when
- [ ] 6 constants exist
- [ ] `PRL_GetApprovalRoute` returns 4 steps for High and 3 for Low/Medium
- [ ] `PRL_StudyRequestForm` shows with no red errors
- [ ] All the tests in 3d pass
- [ ] Screenshots taken

**What you can now say you did:** "Built a validated intake form in Appian SAIL with constant-driven choice lists, cross-field business rules (risk level vs. minors and trial type), and a live preview of the approval route driven by a reusable expression rule."

**Next up — Step 4:** the approval flowchart (process model). The slip finally gets saved, gets a request number, and gets passed from grown-up to grown-up.
