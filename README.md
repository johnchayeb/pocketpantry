# PocketPantry

A mobile app that helps students who live alone track the food they have at home and see what expires soon, so they use it in time.

**Name:** John Chayeb
**Student ID:** 202400056
**Course:** GIN528 – Mobile Programming, Fall 2026/2027 (Final Exam, Part 1)

## My personal rules

| Rule | How I got it from my ID (202400056) | Result |
|------|-------------------------------------|--------|
| **A. Soon threshold** | The last digit is **6**, and 1 or 6 → 3 days | **3 days** |
| **B. Sort order** | The second-to-last digit is **5**, which is odd → by name | **By name** (A–Z; same name → fewest days left first) |
| **C. Extra field** | The digits add up to 2+0+2+4+0+0+0+5+6 = **19**; 19 ÷ 3 = 6 remainder **1** → Storage location | **Storage location** (Fridge, Freezer or Pantry) |

Status rule: `daysLeft = expiry date − today` in calendar days.
- `daysLeft < 0` → **Expired** (red)
- `0 ≤ daysLeft ≤ 3` → **Soon** (orange)
- `daysLeft > 3` → **OK** (green)

## Features

- List sorted by name, with status label, days text ("in 7 days", "today", "1 day ago") and storage location. The title shows the item count, e.g. `PocketPantry (3)`, and an empty list shows "Your pantry is empty".
- Add / Edit form with validation: required name of at most 40 characters, expiry date picker that blocks past dates when adding, and storage location chosen from a list. Each invalid field shows a message and nothing is saved until the form is valid.
- Barcode lookup with the Open Food Facts web service, with a progress indicator, a disabled button while waiting, "Product not found" and "No connection, try again" messages.
- Detail screen showing all fields, with Edit and a Delete button that opens a confirmation dialog "Delete <name>?" with Cancel and Delete.
- Items are saved on the phone with `shared_preferences` and are still there after closing and reopening the app.
- Automated tests for the status rule and the sort rule.

## Framework

**Flutter (Dart).** I chose it because one codebase builds an Android APK, it has ready-made Material widgets for forms, date pickers and dialogs, and hot reload made testing quick.

## How to run the app

1. Install Flutter and Android Studio (Android SDK).
2. Start an Android emulator, or plug in an Android phone with USB debugging on.
3. In the project folder run:

```
flutter pub get
flutter run
```

To build the Android APK:

```
flutter build apk --release
```

The file is created at `build/app/outputs/flutter-apk/app-release.apk`.

## How to run the tests

```
flutter test
```

The tests cover the status rule and the sort rule, including the tie-break for items with the same name.

## Screenshots

<table>
  <tr>
    <td align="center"><b>List<br>(sorted by name, 3 statuses)</b><br><img src="screenshots/List.jpeg" width="230"></td>
    <td align="center"><b>Empty list</b><br><img src="screenshots/empty.jpeg" width="230"></td>
    <td align="center"><b>Detail screen</b><br><img src="screenshots/details.jpeg" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Delete dialog</b><br><img src="screenshots/delete.jpeg" width="230"></td>
    <td align="center"><b>Add item</b><br><img src="screenshots/add.jpeg" width="230"></td>
    <td align="center"><b>Add item with validation errors</b><br><img src="screenshots/add-error.jpeg" width="230"></td>
  </tr>
  <tr>
    <td align="center"><b>Edit item</b><br><img src="screenshots/edit.jpeg" width="230"></td>
    <td></td>
    <td></td>
  </tr>
</table>

## One thing I would improve

I would add a camera barcode scanner, so the user does not have to type the barcode number by hand.