# TAU CSC307 Holiday Apps

Four independent Flutter applications by **Goodluck Ihimoyan** (matric no. **24/10MSC029**), Computer Science, 300 level.

- Flutter SDK: 3.50.4 stable / Dart 3.14.4.
- Repository: `tau-csc307-holiday-24-10msc029`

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

Each folder is an independent Flutter app with Android platform files. To run
one on an Android phone or emulator:

```powershell
cd app1_profile_card
flutter pub get
flutter devices
flutter run -d <device-id>
```

Install Android Studio and create/start an Android emulator, or enable USB
debugging on an Android phone and connect it. Run the commands from the chosen
app's folder; replace `app1_profile_card` with `app2_unit_converter`,
`app3_expense_tracker`, or `app4_notes_app` to run a different app. The notes
app needs network access once to fetch `shared_preferences`; note data itself
stays on-device.

To check an app on desktop without an Android device:

```powershell
cd app1_profile_card
flutter run -d chrome
```

Choose the folder for the app you want to check. All four apps have widget
tests; run `flutter test` from an app folder.

In VS Code, open this repository folder, then run **Terminal → Run Task** and
choose one of the four **Run App** tasks. Chrome is a convenient way to verify
the app without installing Android Studio, but the built apps target Android
phones and emulators too.

## Edit the source locally

Open the repository folder in VS Code and use Explorer to open the app you want
to change. Each app's screen and logic are in its `lib/main.dart`; its widget
tests are in `test/widget_test.dart`. Save your changes, then open a terminal in
that app's folder and run:

```powershell
flutter test
flutter run -d chrome
```

Replace the app folder with `app1_profile_card`, `app2_unit_converter`,
`app3_expense_tracker`, or `app4_notes_app`. Review your edits with `git diff`
before committing or pushing them.

## Project status

All four apps have Android/web platform scaffolding, local widget tests, and
two screenshots per app. Screenshots show phone-sized layouts. App 2's widget
tests cover a live conversion, invalid credit-unit input, weighted GPA, and
course removal.
