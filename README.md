# GymDesk

A small offline front desk for **Northline Athletic**. It keeps members, plan coverage, renewals, and daily check-ins on the device. The first launch opens with sample members so the desk is ready to click through.

## What it shows

- Dashboard with member counts, people expiring within 7 days, and today's check-ins
- Member list with search and status filters
- Add, edit, and remove members
- Three plans: Monthly (₹1,500), Quarterly (₹4,000), Yearly (₹12,000)
- Renewal that extends a live plan from the day after it ends
- One check-in per member per day, and no check-in after coverage lapses
- SQLite on the device, with Provider for screen state

## Stack

- Flutter (Material 3) and Dart
- Provider
- sqflite, plus sqflite_common_ffi so the same database runs on Windows
- intl for dates

## Run

```bash
cd gym_desk
flutter pub get
flutter run
```

On this machine the Flutter SDK is installed at `%USERPROFILE%\flutter`. If `flutter` is not recognized, add `%USERPROFILE%\flutter\bin` to your user Path, then open a new terminal.

Android is the main target. Windows desktop also runs when Visual Studio with the desktop C++ workload is installed. Windows plugin builds need Developer Mode (`start ms-settings:developers`).

## Project layout

```text
lib/
  main.dart                  app start and desktop SQLite setup
  domain/membership_rules.dart   coverage dates and status
  data/                      SQLite schema, seed data, row models
  state/gym_controller.dart  screen state
  screens/                   desk, members, check-ins, forms
```

## Rules worth mentioning

- A plan includes its start date. A 30-day plan that starts on 1 June runs through 30 June.
- Status is active, expiring (7 days or fewer), or expired.
- Renewing a live membership starts the next period the day after the current end, so paid days are kept.
- Renewing a lapsed membership starts today.
- Editing a name, phone, or note keeps the current coverage. Changing the plan or the joined date recalculates one period from the joined date.
- Check-in is refused when coverage has lapsed, and a member can check in only once per day.

## Resume lines

- Built GymDesk, an offline Flutter app for a gym front desk that tracks members, plan coverage, renewals, and daily check-ins.
- Modeled membership status in Dart (active, expiring within 7 days, expired) and stored members, plans, and check-ins in SQLite.
- Used Provider across a dashboard, searchable member list, and check-in history, with seeded demo data so the app is usable on first launch.

## Tests

```bash
flutter test
```

The tests cover the date rules, seeded statuses, renewal, check-in limits, and a widget pass through search, a lapsed member, and adding a member.
