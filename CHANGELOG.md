## 2.0.0

- **Breaking:** the pickers now use `package:material_ui`, the Material library of current Flutter. In apps on `material_ui`, 1.x failed with "No MaterialLocalizations found". `TimeOfDay` comes from `material_ui` too. Apps on `package:flutter/material.dart` can stay on 1.1.2.
- **Breaking:** requires Flutter 3.44 and Dart 3.12.
- Replace the unmaintained `numberpicker` dependency with a built-in wheel.
- The wheels can be dragged with a mouse, tapped, moved with the arrow keys, and used with a screen reader.
- Keep the picked day when scrolling past a shorter month: January 31 comes back as March 31, not March 28.
- `PersianDateTimeStyle` text styles without a color now follow the theme instead of being black, so a custom accent color stays readable in dark mode. The save button uses the accent color by default.
- Fix the dialog overflowing on short screens, such as a phone in landscape, and with large text.
- Rebuild the example app on the current Flutter project template.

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
