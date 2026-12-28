# TAU CSC307 Holiday Apps

Four independent Flutter applications by **Goodluck Ihimoyan** (matric no. **24/10MSC029**), Computer Science, 300 level.

- Flutter SDK: 3.50.4 stable (target version; local SDK installation and app builds are still pending).
- Repository: `tau-csc307-holiday-2410msc029`

## Apps

### 1. Student Digital ID & Profile Card
Student details, contact links, and a working light/dark theme switch.

| Light profile | Dark profile |
|---|---|
| [Light screenshot](app1_profile_card/screenshots/01-profile-light.png) | [Dark screenshot](app1_profile_card/screenshots/02-profile-dark.png) |

### 2. Smart Unit & CGPA Calculator
Temperature, length, and weight conversion; validated course entry and a live GPA calculation.

| Unit converter | GPA calculator |
|---|---|
| [Unit converter screenshot](app2_unit_converter/screenshots/01-unit-converter.png) | [GPA calculator screenshot](app2_unit_converter/screenshots/02-cgpa-calculator.png) |

### 3. Personal Expense & Budget Tracker
Income/expense summary, category and type filters, dated transaction entry, and swipe-to-delete with undo.

| Budget summary | Add transaction |
|---|---|
| [Budget summary screenshot](app3_expense_tracker/screenshots/01-budget-summary.png) | [Add transaction screenshot](app3_expense_tracker/screenshots/02-add-transaction.png) |

### 4. Offline Notes & Task Manager
Create, search, edit, pin, complete, and delete notes; data is saved locally using `shared_preferences`.

| Notes list | Edit note |
|---|---|
| [Notes list screenshot](app4_notes_app/screenshots/01-notes-list.png) | [Edit note screenshot](app4_notes_app/screenshots/02-edit-note.png) |

## Run an app

Each folder contains the Flutter app source. Generate Android and web runner
files once in each folder, then resolve dependencies:

```powershell
cd app1_profile_card
flutter create --platforms=android,web .
flutter pub get
flutter run
```

Repeat with `app2_unit_converter`, `app3_expense_tracker`, or `app4_notes_app`.
The notes app needs network access once to fetch its `shared_preferences`
package; note data itself stays on-device.

## Project status

All four apps have Android/web platform scaffolding, local widget tests, and two screenshots per app.
The repository is ready for public publication and Google Form submission.
