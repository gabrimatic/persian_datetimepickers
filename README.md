# Persian Datetime Pickers

[![pub package](https://img.shields.io/pub/v/persian_datetimepickers.svg)](https://pub.dev/packages/persian_datetimepickers)
[![CI](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)
[![Platform: Flutter](https://img.shields.io/badge/platform-Flutter-blue.svg)]()
[![Dart 3](https://img.shields.io/badge/Dart-3.x-blue.svg)]()

Persian Datetime Pickers gives Flutter apps compact numeric date and time dialogs for Persian (Jalali) and Gregorian workflows. You use it when the standard Material date picker is too calendar-heavy and you want a small picker that stays clear in Persian, English, right-to-left, and left-to-right screens.

The package returns normal Flutter values: `DateTime`, milliseconds since epoch, and `TimeOfDay`. It supports custom labels, custom text styles, date ranges, Jalali conversion, and simple formatting helpers.

<p align="center">
  <img src="example/time.png" width="320" alt="Persian time picker">
  <img src="example/date.png" width="320" alt="Persian date picker">
</p>

## At a Glance

| Surface | What you get |
|---------|--------------|
| Jalali date picker | Numeric year, month, and day picker with Persian labels by default. |
| Gregorian date picker | Same dialog shape with English labels and Gregorian date output. |
| Time picker | 24-hour picker with valid `00:00` through `23:59` support. |
| Range control | `firstDate` and `lastDate` clamp the selectable year, month, and day values. |
| Styling | `PersianDateTimeStyle` controls accent color and text styles, in light and dark mode. |
| Input | Swipe, tap, mouse drag, scroll wheel, keyboard, and screen readers. |
| Persian digits | `persianDigits: true` shows ۱۴۰۳ instead of 1403. |
| Preview line | `previewText` shows the weekday and month name while you scroll. |
| Formatting helpers | `toPersianDate()`, `toFancyString()`, and `TimeOfDay.toFancyString()`. |

## Quick Start

Requirements: **Flutter >= 3.44** and **Dart >= 3.12**.

Version 2 is for apps on [`material_ui`](https://pub.dev/packages/material_ui), the Material library that new Flutter projects use. If your app still imports `package:flutter/material.dart`, use `^1.1.2` until you migrate.

```yaml
dependencies:
  persian_datetimepickers: ^2.0.0
```

```dart
import 'package:persian_datetimepickers/persian_datetimepickers.dart';
```

## Date Picker

Default behavior: the picker opens in Jalali mode and returns a Gregorian `DateTime`.

```dart
final date = await showPersianDatePicker(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime(2035, 12, 31),
);

if (date != null) {
  print(date.toPersianDate());
}
```

Use Gregorian mode when you want English labels and Gregorian number ranges:

```dart
final date = await showPersianDatePicker(
  context: context,
  isJalali: false,
  initialDate: DateTime(2024, 2, 29),
);
```

Show Persian digits, and the weekday and month name of the selection:

```dart
final date = await showPersianDatePicker(
  context: context,
  persianDigits: true,
  previewText: (date) => date.toFancyString(persianDigits: true),
);
```

`firstDate` and `lastDate` are inclusive and count by day. The result is always a local `DateTime` at the start of the picked day.

Use the timestamp helper when storage needs milliseconds:

```dart
final timestamp = await showPersianDatePickerTimestamp(
  context: context,
  firstDate: DateTime(2020),
  lastDate: DateTime(2035, 12, 31),
);
```

## Time Picker

Default behavior: the picker uses a 24-hour clock and returns `TimeOfDay`.

```dart
final time = await showPersianTimePicker(
  context: context,
  initialTime: const TimeOfDay(hour: 0, minute: 5),
);

if (time != null) {
  print(time.toFancyString()); // 00:05
}
```

## Labels

Override any visible dialog label without replacing the picker UI:

```dart
await showPersianDatePicker(
  context: context,
  titleText: 'Select deadline',
  yearLabelText: 'Year',
  monthLabelText: 'Month',
  dayLabelText: 'Day',
  cancelText: 'Back',
  saveText: 'Use date',
);
```

The time picker accepts the same `titleText`, `cancelText`, and `saveText` parameters, plus `hourLabelText` and `minuteLabelText`.

## Keyboard

On web and desktop, focus a wheel and use the arrow keys, Page Up and Page Down for ten steps, Home and End, or type the number. Latin, Persian and Arabic digits work.

## Styling

Set the accent color and text styles with `PersianDateTimeStyle`. A text style without a color follows your app theme:

```dart
await showPersianDatePicker(
  context: context,
  persianDateTimeStyle: PersianDateTimeStyle(
    color: Colors.purple,
    headingStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
    titleStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    numbersStyle: const TextStyle(fontSize: 16),
  ),
);
```

## Migrating From 1.x

1. Move your app to `material_ui`: `dart fix --apply --code=migrate_design_widgets`.
2. Set `persian_datetimepickers: ^2.0.0`.

All functions and parameters of 1.x are still there. `TimeOfDay` now comes from `material_ui`, and styles you pass without a text color follow the theme instead of being black.

## Development

```bash
flutter pub get
flutter analyze
flutter test
dart pub publish --dry-run
```

Run the example:

```bash
cd example
flutter run
```

## Links

[pub.dev](https://pub.dev/packages/persian_datetimepickers) · [GitHub](https://github.com/gabrimatic/persian_datetimepickers) · [Issues](https://github.com/gabrimatic/persian_datetimepickers/issues) · [More packages](https://pub.dev/publishers/gabrimatic.info/packages)
