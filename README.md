# Persian Datetime Pickers

[![pub package](https://img.shields.io/pub/v/persian_datetimepickers.svg)](https://pub.dev/packages/persian_datetimepickers)
[![CI](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/gabrimatic/persian_datetimepickers/blob/master/LICENSE)

Small Persian (Jalali) and Gregorian date and time pickers for Flutter. You scroll numbers instead of searching a calendar, and you get a normal `DateTime` or `TimeOfDay` back.

<p align="center">
  <img src="https://github.com/gabrimatic/persian_datetimepickers/raw/master/example/date.png" width="300" alt="Jalali date picker with Persian digits and a line with the weekday and month name">
  <img src="https://github.com/gabrimatic/persian_datetimepickers/raw/master/example/time.png" width="300" alt="Time picker with Persian digits">
</p>

- Jalali with Persian labels, or Gregorian with English labels
- Date ranges, leap years, and month lengths handled for you
- Latin or Persian digits
- Light and dark mode, large text, and small screens
- Touch, mouse, keyboard, and screen readers

## Quick start

Requirements: **Flutter >= 3.44** and **Dart >= 3.12**, in an app that uses [`material_ui`](https://pub.dev/packages/material_ui). If your app still imports `package:flutter/material.dart`, use version `^1.1.2`.

```sh
flutter pub add persian_datetimepickers
```

```dart
import 'package:persian_datetimepickers/persian_datetimepickers.dart';

final date = await showPersianDatePicker(context: context);

if (date != null) {
  print(date.toPersianDate()); // 1405/10/02
}
```

The result is null when the user cancels.

## Date picker

Limit the range with `firstDate` and `lastDate`. Both are included:

```dart
final date = await showPersianDatePicker(
  context: context,
  initialDate: DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime(2035, 12, 31),
);
```

Show Persian digits, and a line with the weekday and month name of the selection:

```dart
final date = await showPersianDatePicker(
  context: context,
  persianDigits: true,
  previewText: (date) => date.toFancyString(persianDigits: true),
);
```

Pick a Gregorian date:

```dart
final date = await showPersianDatePicker(context: context, isJalali: false);
```

`showPersianDatePickerTimestamp` takes the same options and returns milliseconds since the epoch.

## Time picker

The time picker uses a 24-hour clock:

```dart
final time = await showPersianTimePicker(
  context: context,
  initialTime: const TimeOfDay(hour: 9, minute: 30),
);

print(time?.toFancyString()); // 09:30
```

## Options

Both pickers:

| Option | Default | What it does |
| --- | --- | --- |
| `isJalali` | `true` | Jalali calendar and Persian labels. `false` gives the Gregorian calendar and English labels. |
| `persianDigits` | `false` | Shows ۱۴۰۵ instead of 1405. |
| `persianDateTimeStyle` | your app theme | Accent color and text styles. |
| `titleText`, `cancelText`, `saveText` | by language | Text of the title and buttons. |
| `barrierDismissible` | `true` | Closes the picker with a tap outside. |
| `useRootNavigator` | `true` | Opens above nested navigators. |

Date picker only:

| Option | Default | What it does |
| --- | --- | --- |
| `initialDate` | today | The selected date when the picker opens. |
| `firstDate`, `lastDate` | 1300 to 1500, or 1900 to 2100 | The range you can pick from. |
| `previewText` | none | A line below the wheels that follows the selection. |
| `yearLabelText`, `monthLabelText`, `dayLabelText` | by language | Labels above the wheels. |

Time picker only:

| Option | Default | What it does |
| --- | --- | --- |
| `initialTime` | now | The selected time when the picker opens. |
| `hourLabelText`, `minuteLabelText` | by language | Labels above the wheels. |

## Styling

The pickers follow your app theme. Change the accent color or a text style with `PersianDateTimeStyle`. Text styles without a color stay readable in light and dark mode:

```dart
await showPersianDatePicker(
  context: context,
  persianDateTimeStyle: PersianDateTimeStyle(
    color: Colors.orange,
    headingStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
  ),
);
```

## Keyboard

Focus a wheel with Tab or a click, then:

| Key | What it does |
| --- | --- |
| Up, Down | One step |
| Page Up, Page Down | Ten steps |
| Home, End | First or last value |
| Digits | Jumps to the number you type, in Latin, Persian, or Arabic digits |

## Formatting

```dart
final date = DateTime(2022, 2, 5);

date.toPersianDate();                     // 1400/11/16
date.toPersianDate(persianDigits: true);  // ۱۴۰۰/۱۱/۱۶
date.toFancyString();                     // شنبه، 16 بهمن 1400
date.toFancyString(isJalali: false);      // Saturday, 5 February 2022

const TimeOfDay(hour: 16, minute: 5).toFancyString(); // 16:05
```

## Upgrading from 1.x

1. Move your app to `material_ui`: `dart fix --apply --code=migrate_design_widgets`
2. Set `persian_datetimepickers: ^2.0.0`

Your calls keep working. `TimeOfDay` now comes from `material_ui`, and text styles without a color follow the theme instead of being black. Details: [changelog](https://pub.dev/packages/persian_datetimepickers/changelog).

## Links

[Example](https://github.com/gabrimatic/persian_datetimepickers/tree/master/example) · [API reference](https://pub.dev/documentation/persian_datetimepickers/latest/) · [Issues](https://github.com/gabrimatic/persian_datetimepickers/issues) · [More packages](https://pub.dev/publishers/gabrimatic.info/packages)
