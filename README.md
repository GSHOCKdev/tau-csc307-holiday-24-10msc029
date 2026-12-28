# TAU CSC307 Holiday Apps

Four independent Flutter applications by **Goodluck Ihimoyan** (matric no. **24/10MSC029**), Computer Science, 300 level.

- Flutter SDK: 3.50.4 stable (target version; local SDK installation and app builds are still pending).
- Repository: `tau-csc307-holiday-2410msc029`

## Apps

### 1. Student Digital ID & Profile Card
Student details, contact links, and a working light/dark theme switch.

| Light profile | Dark profile |
|---|---|
| Screenshot pending | Screenshot pending |

### 2. Smart Unit & CGPA Calculator
Temperature, length, and weight conversion; validated course entry and a live GPA calculation.

| Unit converter | GPA calculator |
|---|---|
| Screenshot pending | Screenshot pending |

### 3. Personal Expense & Budget Tracker
Income/expense summary, category and type filters, dated transaction entry, and swipe-to-delete with undo.

| Budget summary | Add transaction |
|---|---|
| Screenshot pending | Screenshot pending |

### 4. Offline Notes & Task Manager
Create, search, edit, pin, complete, and delete notes; data is saved locally using `shared_preferences`.

| Notes list | Edit note |
|---|---|
| Screenshot pending | Screenshot pending |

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

Screenshots must be captured from running apps and added under each app's `screenshots/` directory, then linked above. Flutter SDK installation, analyzer/test runs, the screenshots, public GitHub publication, and Google Form submission are not complete yet.
