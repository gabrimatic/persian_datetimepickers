import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../style/style.dart';
import '../widgets/picker_dialog.dart';

/// Shows a numeric date picker and returns the picked date in milliseconds
/// since the Unix epoch, or null when the user cancels.
///
/// Takes the same arguments as [showPersianDatePicker].
Future<int?> showPersianDatePickerTimestamp({
  required BuildContext context,
  DateTime? initialDate,
  bool isJalali = true,
  PersianDateTimeStyle? persianDateTimeStyle,
  DateTime? firstDate,
  DateTime? lastDate,
  String? titleText,
  String? yearLabelText,
  String? monthLabelText,
  String? dayLabelText,
  String? cancelText,
  String? saveText,
  bool persianDigits = false,
  String Function(DateTime date)? previewText,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) async {
  final picked = await showPersianDatePicker(
    context: context,
    initialDate: initialDate,
    isJalali: isJalali,
    persianDateTimeStyle: persianDateTimeStyle,
    firstDate: firstDate,
    lastDate: lastDate,
    titleText: titleText,
    yearLabelText: yearLabelText,
    monthLabelText: monthLabelText,
    dayLabelText: dayLabelText,
    cancelText: cancelText,
    saveText: saveText,
    persianDigits: persianDigits,
    previewText: previewText,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
  );

  return picked?.millisecondsSinceEpoch;
}

/// Shows a numeric date picker and returns the picked date at local midnight,
/// or null when the user cancels.
///
/// The picker works in Jalali with Persian labels, or in Gregorian with
/// English labels when [isJalali] is false. The result is a normal [DateTime]
/// in both cases.
///
/// [initialDate] defaults to today and is moved into the range from
/// [firstDate] to [lastDate], both inclusive. Without them the range is 1300 to
/// 1500 in Jalali and 1900 to 2100 in Gregorian. Throws an [ArgumentError] when
/// [firstDate] is after [lastDate]. Only the year, month and day of these
/// dates count.
///
/// [persianDigits] shows ۱۴۰۳ instead of 1403. [previewText] adds a line below
/// the wheels that follows the selection, for example the month name and
/// weekday: `previewText: (date) => date.toFancyString()`.
///
/// [barrierDismissible] and [useRootNavigator] work as in [showDialog].
Future<DateTime?> showPersianDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  bool isJalali = true,
  PersianDateTimeStyle? persianDateTimeStyle,
  DateTime? firstDate,
  DateTime? lastDate,
  String? titleText,
  String? yearLabelText,
  String? monthLabelText,
  String? dayLabelText,
  String? cancelText,
  String? saveText,
  bool persianDigits = false,
  String Function(DateTime date)? previewText,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) async {
  final range = _DatePickerRange.fromDates(
    isJalali: isJalali,
    firstDate: firstDate,
    lastDate: lastDate,
  );
  // What the user asked for, before it is moved into the range. Scrolling from
  // January 31 past February keeps the 31 for the months that have it.
  var wanted = _CalendarDate.fromDateTime(
    initialDate ?? DateTime.now(),
    isJalali: isJalali,
  );
  var selected = range.clamp(wanted);

  void select(_CalendarDate date) {
    wanted = date;
    selected = range.clamp(date);
  }

  return showPickerDialog<DateTime>(
    context: context,
    textDirection: isJalali ? TextDirection.rtl : TextDirection.ltr,
    style: persianDateTimeStyle,
    titleText: titleText ?? (isJalali ? 'انتخاب تاریخ' : 'Pick a date'),
    cancelText: cancelText ?? (isJalali ? 'لغو' : 'Cancel'),
    saveText: saveText ?? (isJalali ? 'ثبت' : 'Save'),
    separator: '/',
    persianDigits: persianDigits,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    previewText: previewText,
    columns: () => [
      PickerColumn(
        label: yearLabelText ?? (isJalali ? 'سال' : 'Year'),
        value: selected.year,
        minValue: range.first.year,
        maxValue: range.last.year,
        loop: false,
        flex: 4,
        onChanged: (value) => select(wanted.copyWith(year: value)),
      ),
      PickerColumn(
        label: monthLabelText ?? (isJalali ? 'ماه' : 'Month'),
        value: selected.month,
        minValue: range.minMonth(selected.year),
        maxValue: range.maxMonth(selected.year),
        flex: 3,
        onChanged: (value) =>
            select(_CalendarDate(selected.year, value, wanted.day)),
      ),
      PickerColumn(
        label: dayLabelText ?? (isJalali ? 'روز' : 'Day'),
        value: selected.day,
        minValue: range.minDay(selected.year, selected.month),
        maxValue: range.maxDay(selected.year, selected.month),
        flex: 3,
        onChanged: (value) => select(selected.copyWith(day: value)),
      ),
    ],
    selected: () => isJalali
        ? Jalali(selected.year, selected.month, selected.day).toDateTime()
        : DateTime(selected.year, selected.month, selected.day),
  );
}

class _CalendarDate implements Comparable<_CalendarDate> {
  const _CalendarDate(this.year, this.month, this.day);

  factory _CalendarDate.fromDateTime(DateTime date, {required bool isJalali}) {
    if (!isJalali) return _CalendarDate(date.year, date.month, date.day);

    // Dates like DateTime(9999) are a common way to say "no limit", but the
    // Jalali calendar can only be computed for a part of them.
    final day = DateTime.utc(date.year, date.month, date.day);
    final jalali = day.isBefore(Jalali.min.toUtcDateTime())
        ? Jalali.min
        : day.isAfter(Jalali.max.toUtcDateTime())
        ? Jalali.max
        : Jalali.fromDateTime(date);
    return _CalendarDate(jalali.year, jalali.month, jalali.day);
  }

  final int year;
  final int month;
  final int day;

  _CalendarDate copyWith({int? year, int? month, int? day}) {
    return _CalendarDate(
      year ?? this.year,
      month ?? this.month,
      day ?? this.day,
    );
  }

  @override
  int compareTo(_CalendarDate other) {
    final yearCompare = year.compareTo(other.year);
    if (yearCompare != 0) return yearCompare;

    final monthCompare = month.compareTo(other.month);
    if (monthCompare != 0) return monthCompare;

    return day.compareTo(other.day);
  }
}

class _DatePickerRange {
  const _DatePickerRange({
    required this.isJalali,
    required this.first,
    required this.last,
  });

  factory _DatePickerRange.fromDates({
    required bool isJalali,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    final defaultFirst = isJalali ? Jalali(1300).toDateTime() : DateTime(1900);
    final defaultLast = isJalali
        ? Jalali(1500, 12, 29).toDateTime()
        : DateTime(2100, 12, 31);

    final first = _CalendarDate.fromDateTime(
      firstDate ?? defaultFirst,
      isJalali: isJalali,
    );
    final last = _CalendarDate.fromDateTime(
      lastDate ?? defaultLast,
      isJalali: isJalali,
    );

    if (first.compareTo(last) > 0) {
      throw ArgumentError.value(
        firstDate,
        'firstDate',
        'must be on or before lastDate',
      );
    }

    return _DatePickerRange(isJalali: isJalali, first: first, last: last);
  }

  final bool isJalali;
  final _CalendarDate first;
  final _CalendarDate last;

  _CalendarDate clamp(_CalendarDate date) {
    final year = date.year.clamp(first.year, last.year).toInt();
    final month = date.month.clamp(minMonth(year), maxMonth(year)).toInt();
    final day = date.day
        .clamp(minDay(year, month), maxDay(year, month))
        .toInt();
    return _CalendarDate(year, month, day);
  }

  int minMonth(int year) => year == first.year ? first.month : 1;

  int maxMonth(int year) => year == last.year ? last.month : 12;

  int minDay(int year, int month) {
    if (year == first.year && month == first.month) {
      return first.day;
    }

    return 1;
  }

  int maxDay(int year, int month) {
    final rangeLimit = year == last.year && month == last.month
        ? last.day
        : null;
    final calendarLimit = _daysInMonth(year, month);
    return rangeLimit == null
        ? calendarLimit
        : rangeLimit.clamp(1, calendarLimit).toInt();
  }

  int _daysInMonth(int year, int month) => isJalali
      ? Jalali(year, month).monthLength
      : DateTime(year, month + 1, 0).day;
}
