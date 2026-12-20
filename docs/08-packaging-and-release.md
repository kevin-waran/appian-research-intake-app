# 8. Packaging and Release

| | |
|---|---|
| **Purpose** | Back up the application, publish evidence of the working build and finalize the repository |
| **Prerequisites** | Build complete; [test plan](07-test-plan.md) executed |

> **Note on UI labels.** Labels may differ slightly by Appian release; use the closest equivalent.

---

## 8.1 Export the application

1. In Appian Designer, open **PRL Study Intake** and choose **Export** (application package).
2. If Appian offers database scripts for the record types' tables, download them as well.
3. Commit the files to the repository:

| File | Location |
|---|---|
| Application package | `appian-package/PRL_Study_Intake.zip` |
| Database scripts (if provided) | `appian-package/database/` |

The package contains application design objects only, not data. Sample data is reloaded with `PRL_DataLoader` ([section 1.6](01-setup-and-data-model.md#16-sample-data)).

**Environment retention.** Community Edition environments may be deactivated after a period of inactivity. Sign in regularly, and re-export after every change.

## 8.2 Import into another environment

1. Create the record type tables, either by running the database scripts or by letting Appian create them during import.
2. In Appian Designer, choose **Import** and select the package.
3. Add users to the PRL groups.
4. Load the sample data with `PRL_DataLoader`.

## 8.3 Screenshots

Capture each screenshot at a browser width of at least 1400 px, using the fictional data only. Store them in `screenshots/`:

| File | Content |
|---|---|
| `dashboard.png` | Dashboard with KPIs and charts |
| `request-summary.png` | Summary view of a High-risk request, showing the progress indicator |
| `request-history.png` | History view of the E2E-04 request (returned, resubmitted, approved) |
| `process-model.png` | *PRL Study Request Approval* in the process modeler |
| `request-form.png` | Request form displaying validation messages |
| `menu-by-role.png` | Site navigation for a researcher and an administrator, side by side |

Once the files are committed, add this gallery to the README below the introduction:

```markdown
## Screenshots
| Dashboard | Request summary |
|---|---|
| ![Dashboard](screenshots/dashboard.png) | ![Request summary](screenshots/request-summary.png) |
| **Audit history** | **Approval process** |
| ![History](screenshots/request-history.png) | ![Process model](screenshots/process-model.png) |
| **Validated request form** | **Navigation by role** |
| ![Form](screenshots/request-form.png) | ![Menus](screenshots/menu-by-role.png) |
```

## 8.4 Demonstration video

A 2–3 minute screen recording, made with a free tool (OBS Studio, Xbox Game Bar or macOS screen recording) and published as an unlisted YouTube video.

| Time | Content |
|---|---|
| 0:00 | Context: purpose of the app; the InfoPath → Power Apps pattern rebuilt on Appian |
| 0:15 | Request form: validation rules and the risk-based route preview |
| 0:45 | Screening: work queue, Pass, reviewer selection |
| 1:15 | Scientific review of a High-risk request; the Ethics Review stage is added automatically |
| 1:45 | Request summary and audit history |
| 2:15 | Role-based access: Access Check and navigation by role |
| 2:40 | Repository: documentation, code and test results |

Prepare a High-risk request waiting at Scientific Review before recording.

## 8.5 Release checklist

- [ ] Application package and database scripts committed to `appian-package/`
- [ ] All 45 test cases executed and results recorded in `testing/TEST-RESULTS.md`
- [ ] Defects fixed and re-tested
- [ ] Screenshots committed; gallery added to the README
- [ ] Demo video link added to the README
- [ ] README *Project status* table updated
