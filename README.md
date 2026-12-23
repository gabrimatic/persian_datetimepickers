# Persian Datetime Pickers

[![pub package](https://img.shields.io/pub/v/persian_datetimepickers.svg)](https://pub.dev/packages/persian_datetimepickers)
[![CI](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml/badge.svg)](https://github.com/gabrimatic/persian_datetimepickers/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](https://github.com/gabrimatic/persian_datetimepickers/blob/master/LICENSE)

**Persian (Jalali) and Gregorian date and time pickers for Flutter, as a dialog or right inside your page.**

People scroll to a date instead of searching a calendar, which is quick for birthdays and deadlines. You get a normal `DateTime` or `TimeOfDay` back.

<p align="center">
  <img src="https://github.com/gabrimatic/persian_datetimepickers/raw/master/assets/hero.png" width="860" alt="A Jalali dialog with month names, the same wheels inside a Persian page, and a Gregorian dialog in dark mode">
</p>

[Date](#date-picker) · [Time](#time-picker) · [Inside a page](#inside-a-page-or-bottom-sheet) · [Options](#options) · [Styling](#styling) · [Keyboard](#keyboard) · [Formatting](#formatting)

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

The result is null when the person cancels.

<p align="center">
  <img src="https://github.com/gabrimatic/persian_datetimepickers/raw/master/assets/demo.gif" width="300" alt="Opening the Jalali picker, scrolling the month and the year, and saving the date">
</p>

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

Show Persian digits, month names, and a line with the full date:

```dart
final date = await showPersianDatePicker(
  context: context,
  persianDigits: true,
  monthNames: MonthNames.jalali,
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

Offer only every 15 minutes with `minuteInterval: 15`.

## Inside a page or bottom sheet

`PersianDatePicker` and `PersianTimePicker` are the same wheels as widgets. They report every change:

```dart
PersianDatePicker(
  initialDate: birthday,
  lastDate: DateTime.now(),
  monthNames: MonthNames.jalali,
  onChanged: (date) => setState(() => birthday = date),
)
```

For a bottom sheet, put the widget into `showModalBottomSheet`. Set `isScrollControlled: true` there, so it also fits small screens with large text.

## Options

For all pickers:

| Option | Default | What it does |
| --- | --- | --- |
| `isJalali` | `true` | Jalali calendar and Persian labels. `false` gives the Gregorian calendar and English labels. |
| `persianDigits` | `false` | Shows ۱۴۰۵ instead of 1405. |
| `persianDateTimeStyle` | your app theme | Accent color and text styles. |
| `textDirection` | by language | Direction of the labels and the dialog. |

For dates:

| Option | Default | What it does |
| --- | --- | --- |
| `initialDate` | today | The date at the start. |
| `firstDate`, `lastDate` | 1300 to 1500, or 1900 to 2100 | The range, both days included. |
| `monthNames` | none | Twelve names to show instead of numbers. `MonthNames` has Persian, Dari, and English ones. |
| `yearLabelText`, `monthLabelText`, `dayLabelText` | by language | Labels above the wheels. |

For times:

| Option | Default | What it does |
| --- | --- | --- |
| `initialTime` | now | The time at the start. |
| `minuteInterval` | `1` | Minutes from one step to the next. |
| `hourLabelText`, `minuteLabelText` | by language | Labels above the wheels. |

For the dialogs:

| Option | Default | What it does |
| --- | --- | --- |
| `titleText`, `cancelText`, `saveText` | by language | Text of the title and buttons. |
| `previewText` | none | A line below the date wheels that follows the selection. |
| `barrierDismissible` | `true` | Closes the dialog with a tap outside. |
| `useRootNavigator` | `true` | Opens above nested navigators. |
| `routeSettings` | none | Name and arguments of the route, for example for analytics. |

## Styling

The pickers follow your app theme, Material or Cupertino. Change the accent color or a text style with `PersianDateTimeStyle`. Text styles without a color stay readable in light and dark mode:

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

On web and desktop, a dialog opens with the first wheel ready for the keyboard. For the widgets, set `autofocus: true`.

| Key | What it does |
| --- | --- |
| Left, Right, Tab | Another wheel |
| Up, Down | One step |
| Page Up, Page Down | Ten steps |
| Home, End | First or last value |
| Digits | Jumps to the number you type, in Latin, Persian, or Arabic digits |
| Enter | Saves the dialog |
| Escape | Closes the dialog, unless `barrierDismissible` is `false` |

## Formatting

```dart
final date = DateTime(2022, 2, 5);

date.toPersianDate();                     // 1400/11/16
date.toPersianDate(persianDigits: true);  // ۱۴۰۰/۱۱/۱۶
date.toFancyString();                     // شنبه، 16 بهمن 1400
date.toFancyString(persianDigits: true);  // شنبه، ۱۶ بهمن ۱۴۰۰
date.toFancyString(isJalali: false);      // Saturday, 5 February 2022

const TimeOfDay(hour: 16, minute: 5).toFancyString(); // 16:05
```

## Upgrading from 1.x

1. Move your app to `material_ui`: `dart fix --apply --code=migrate_design_widgets`
2. Set `persian_datetimepickers: ^2.0.0`

Your calls keep working. `TimeOfDay` now comes from `material_ui`, and text styles without a color follow the theme instead of being black. Details: [changelog](https://pub.dev/packages/persian_datetimepickers/changelog).

## Links

[Example](https://github.com/gabrimatic/persian_datetimepickers/tree/master/example) · [API reference](https://pub.dev/documentation/persian_datetimepickers/latest/) · [Issues](https://github.com/gabrimatic/persian_datetimepickers/issues) · [More packages](https://pub.dev/publishers/gabrimatic.info/packages)
