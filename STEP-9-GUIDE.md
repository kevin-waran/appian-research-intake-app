# Step 9 — Package it, show it off, and put it on your resume 🎁

> Pinecone Research Lab and everything in it is made up. Cost: $0.
> 🔎 = Appian's screens may look a little different from this description. Look for the closest match.

## 🧒 The 5-year-old version

You built the toy and tested it. Now:
1. **Put a copy in a safe box** 📦 (export the app), in case the free playground gets switched off.
2. **Take nice photos** 📸 for the toy's box (screenshots in the README).
3. **Make a short movie** 🎬 showing it working (a 2–3 minute demo video).
4. **Tell people about it** 📝 (resume, LinkedIn, interviews).

---

## 9a. Export the app (your safe box)

🔎 In Appian Designer, open your application → **Export** (often in the application's menu, sometimes called *Export Application* or *Export Package*). Appian downloads a **.zip** file.

Also look for the **database scripts** 🔎. Appian may offer to download the SQL that creates your tables (in the record type's data-model settings, or offered during export). Download them too if they're there.

Put them in the repo:
| File | Save it as |
|---|---|
| The app zip | `appian-package/PRL_Study_Intake.zip` |
| Database script(s), if any | `appian-package/database/…sql` |

How to add them to GitHub without any tools: open your repo on github.com → open (or create) the `appian-package` folder → **Add file → Upload files** → drag the zip in → **Commit changes**. Or send them to me and I'll add them.

⚠️ **The export holds the app's *design*, not the data.** That's good: your fake data can be rebuilt any time with the loader from Step 2½.

🔁 **Habit:** export again after **any** change. Community Edition environments can be switched off if you don't log in for a while, so **log in at least every couple of weeks**, and keep the latest zip on GitHub.

---

## 9b. Screenshots for the README

Your README already has a hidden picture gallery waiting. Save these 6 screenshots into the `screenshots/` folder with **exactly** these names:

| File name | What to capture | From step |
|---|---|---|
| `dashboard.png` | Dashboard: 4 big numbers + charts | 7 |
| `request-summary.png` | A High-risk request's Summary page with the progress bar | 5 |
| `request-history.png` | History timeline of the "returned, fixed, approved" request (E04) | 5 / 8 |
| `process-model.png` | The main process model in the Process Modeler | 4 |
| `request-form.png` | The request form showing 2–3 red validation messages | 3 |
| `menu-by-role.png` | Two menus side by side: researcher vs. admin | 7 |

**Tips for nice screenshots:**
- Zoom the browser to **90–100%** and make the window wide (1400 px or more).
- Use the **fake data**. Never real names, emails or anything from a real job.
- Crop out your browser bar and bookmarks.
- Windows: **Win + Shift + S**. Mac: **Cmd + Shift + 4**.

Upload them to the `screenshots/` folder on GitHub (Add file → Upload files). Then **tell me** and I'll switch on the gallery in the README. (Or remove the two `SCREENSHOTS` comment lines in the README yourself.)

---

## 9c. The demo video (2–3 minutes)

**Free tools:**
- **OBS Studio** (free, Windows / Mac / Linux), or
- **Windows:** Xbox Game Bar (**Win + G**) or Clipchamp (built in), or
- **Mac:** **Cmd + Shift + 5** (built-in screen recording)

Upload to **YouTube as "Unlisted"** (free; only people with the link can see it). Put the link in the README where it says *Demo video: (coming soon)*.

### Script (read it out loud while you click)
Before recording, prepare **one fresh High-risk request** that's waiting at Scientific Review, so you don't have to fill in the whole form on camera.

| Time | Show | Say |
|---|---|---|
| 0:00–0:15 | The site's **Dashboard** | "This is a study intake and approval app I built in Appian Community Edition for a made-up research lab. It takes the InfoPath-to-Power Apps pattern (form, list, approvals, audit) and rebuilds it on Appian." |
| 0:15–0:45 | **New Request**: show the form, trigger 2 validation errors, pick **High** risk so the "what happens next" box shows Ethics Review | "Researchers fill in a validated form. Business rules stop mistakes. For example, a study with children can't be low risk. The form previews the approval route: high-risk studies get an extra ethics review." |
| 0:45–1:15 | **Home** as coordinator → open the Screening task → choose **Pass** and pick a reviewer | "Each role has a work queue. The intake coordinator screens the request and routes it to a specific scientific reviewer." |
| 1:15–1:45 | The prepared request: Scientific Review → **Recommend** → show that **Ethics Review** appeared | "The reviewer recommends it. Because it's high risk, the process automatically adds the ethics review. All the routing logic lives in one expression rule with 21 automated test cases." |
| 1:45–2:15 | The request's **Summary** (badge, progress bar), then the **History** tab | "Every step is recorded: who, when, and the status before and after. The history can't be edited; the process only adds to it." |
| 2:15–2:40 | **Access Check** as admin, then a researcher's menu (or your `menu-by-role` screenshot) | "Access is role-based with record-level security. Researchers only see their own requests, reviewers only see what's assigned to them, and only admins see the audit report." |
| 2:40–2:55 | GitHub repo page | "The guides, code, test plan and results are all on GitHub. Thanks for watching!" |

**Tips:** do a practice run first. It's fine to pause the recording between scenes. Speak slowly; nobody minds a simple video.

---

## 9d. Tick your README boxes

Open `README.md` on GitHub → ✏️ edit → change `- [ ]` to `- [x]` for each finished step → **Commit changes**. Also fill in the summary line at the top of `testing/TEST-RESULTS.md`.

---

## 9e. Resume, LinkedIn and interviews

Your resume bullets, a LinkedIn post and interview answers are in a **separate private notes file** I gave you in the chat. They're not in this public repo, on purpose: recruiters don't need to see your interview prep! 😉

**Golden rule:** only claim what you actually built and tested. If a step wasn't finished, or a test was "Not run", say so. Honest and specific beats big and vague.

---

## 9f. Free ways to keep learning (optional)

- **Appian Academy Online** has free self-paced courses (records, process models, SAIL).
- The **Appian Community** forum is free. Searching it for error messages solves most problems.
- Appian **certifications** exist, but the exam usually **costs money**, so it's optional. Your project already shows the skills.

---

## ✅ Step 9 (and the whole project!) done when
- [ ] App exported → `appian-package/` on GitHub
- [ ] 6 screenshots in `screenshots/`, gallery switched on
- [ ] Demo video on YouTube (unlisted), link in the README
- [ ] README build boxes ticked; test results filled in
- [ ] Resume and LinkedIn updated from your private notes
- [ ] 🎉 Celebrate. You built a real workflow app!
