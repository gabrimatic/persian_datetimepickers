## 2.1.0

New:

- `PersianDatePicker` and `PersianTimePicker` are the wheels as widgets, for a page, a form, or a bottom sheet.
- `monthNames` shows names instead of month numbers. `MonthNames` has the Persian, Dari, and English ones, and you can pass your own.
- `minuteInterval` offers only every 5, 10, or 15 minutes.
- `textDirection` sets the direction independent of the calendar, for a Gregorian picker in a Persian app.
- `routeSettings` for the dialogs.
- On web and desktop, the first wheel has the keyboard focus when a dialog opens. Left and Right move between the wheels, and Enter saves.
- In a `CupertinoApp`, the pickers use its primary color and follow its dark mode.

Fixed:

- Near `firstDate` or `lastDate`, the month and day wheels wrapped around and showed Farvardin right after Aban. They stop at the edge now.
- When `initialDate` was outside the range, changing the year could bring back a month that was never shown.
- Persian weekdays are written correctly: چهارشنبه instead of چهار شنبه.
- A `PersianDateTimeStyle` without a color turned the pickers blue. They use the color of your theme now.
- A slowly turned mouse wheel did nothing on macOS.
- The time picker shows two digits, such as 16:05 instead of 16:5.
- With large text on a phone in landscape, the selected row was hidden.
- Screen readers announce the title of the dialog instead of "Alert", and no longer read every change twice.
- Quick taps on a wheel were lost while it was still moving.
- A wheel that moved there and back in one moment could show one number and save another.
- With a screen reader on the web, the arrow keys could move another wheel than the one in focus.
- The dialog threw in a `CupertinoApp` in any language but English, and keeps the font of the app now.
- When a window changes its size, the wheel in focus keeps the focus.

## 2.0.0

Breaking:

- The pickers use `package:material_ui`, the Material library of current Flutter, and need Flutter 3.44 and Dart 3.12. In apps on `material_ui`, 1.x failed with "No MaterialLocalizations found". `TimeOfDay` comes from `material_ui` too.
- Month, day, hour and minute now continue at the other end, so December is one step from January. The year stops at the ends of its range.
- `PersianDateTimeStyle` text styles without a color follow the theme instead of being black, so a custom accent color stays readable in dark mode. The save button uses the accent color by default.

New:

- `persianDigits` shows ۱۴۰۳ instead of 1403, in the pickers and in `toPersianDate` and `toFancyString`.
- `previewText` adds a line that follows the selection, for example the weekday and month name.
- `barrierDismissible` and `useRootNavigator`.
- The pickers also open in apps without a `MaterialApp`, such as a `CupertinoApp`.
- The wheels can be dragged with a mouse, tapped, and used with a screen reader. With a keyboard, use the arrow, Page Up, Page Down, Home and End keys, or type the number in Latin, Persian or Arabic digits.

Fixed:

- Dates such as `DateTime(9999)` for `firstDate` or `lastDate` threw a `DateException`.
- The picked day is kept when you scroll past a shorter month: January 31 comes back as March 31, not March 28.
- A double tap on a button could close the page below the dialog.
- An open picker kept its old colors when the app switched between light and dark.
- The dialog overflowed on short screens, such as a phone in landscape, and with large text.
- One notch of a mouse wheel moves one number.

Also:

- Replaced the unmaintained `numberpicker` dependency with a built-in wheel.
- Rebuilt the example app on the current Flutter project template.

## 1.1.2

- Fix `PersianDateTimeStyle.color` being ignored under Material 3: the selected numbers now use the style accent color again.
- Keep the host app theme inside the pickers instead of replacing it with a bare `ThemeData`.
- Default dialog text now follows the theme's on-surface color, so pickers stay readable in dark mode.

## 1.1.1

- Use a standard MIT license file so pub.dev recognizes the package license.

## 1.1.0

- Update the package for Dart 3 and current Flutter stable.
- Add root analyzer and widget test coverage.
- Add `firstDate` and `lastDate` support to date picker APIs.
- Add custom dialog label parameters for date and time pickers.
- Fix invalid date selections by clamping day values to the selected month and range.
- Fix midnight time selection by allowing hour `0`.
- Update direct dependencies to `numberpicker` 2.1.2 and `shamsi_date` 1.1.1.
- Refresh README, example code, and package metadata.

## 1.0.3+2

- Updated to Flutter 3.0.0.
- Updated README.

## 1.0.3+1

- Fixed pub issues.

## 1.0.3

- Added `PersianDateTimeStyle` for dialog customization.
- Added Windows and Web platforms to the example.
- **Breaking:** removed the `color` field from dialogs. Use `PersianDateTimeStyle` instead.

## 1.0.2+1

- Added custom color support to pickers.
- Added `DateTime.toFancyString`.
- Added `TimeOfDay.toFancyString`.
- Added `String.addExtraZero`.
- Updated the example.

## 1.0.1+1

- Fixed README screenshot sizing.

## 1.0.1

- Added `toPersianDate`.
- Fixed picker direction.
- Added Scaffold and AppBar widgets to the example.
- Added Android and iOS directories to the example.
- Added screenshots to the example.

## 1.0.0

- Added null-safety support.
