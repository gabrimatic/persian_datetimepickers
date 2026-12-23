import 'package:material_ui/material_ui.dart';

import '../models/date_selection.dart';
import '../style/style.dart';
import '../utils/digits.dart';
import '../widgets/picker_dialog.dart';
import '../widgets/wheel_row.dart';

/// Shows a numeric date picker and returns the picked date in milliseconds
/// since the Unix epoch, or null when the person cancels.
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
  List<String>? monthNames,
  String Function(DateTime date)? previewText,
  TextDirection? textDirection,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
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
    monthNames: monthNames,
    previewText: previewText,
    textDirection: textDirection,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
  );

  return picked?.millisecondsSinceEpoch;
}

/// Shows a date picker dialog and returns the picked date at the start of that
/// day in local time, or null when the person cancels.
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
/// [persianDigits] shows ۱۴۰۳ instead of 1403. [monthNames] shows names instead
/// of month numbers, for example `MonthNames.jalali`. [previewText] adds a line
/// below the wheels that follows the selection, for example the weekday:
/// `previewText: (date) => date.toFancyString()`.
///
/// [textDirection] changes the direction of the dialog, which is right to left
/// for Jalali and left to right for Gregorian. [barrierDismissible],
/// [useRootNavigator] and [routeSettings] work as in [showDialog].
///
/// To show the wheels inside a page or a bottom sheet, use
/// [PersianDatePicker].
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
  List<String>? monthNames,
  String Function(DateTime date)? previewText,
  TextDirection? textDirection,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) async {
  _checkMonthNames(monthNames);
  final initial = DateSelection(
    isJalali: isJalali,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  ).dateTime;
  final direction =
      textDirection ?? (isJalali ? TextDirection.rtl : TextDirection.ltr);

  return showPickerDialog<DateTime>(
    context: context,
    textDirection: direction,
    style: persianDateTimeStyle,
    titleText: titleText ?? (isJalali ? 'انتخاب تاریخ' : 'Pick a date'),
    cancelText: cancelText ?? (isJalali ? 'لغو' : 'Cancel'),
    saveText: saveText ?? (isJalali ? 'ثبت' : 'Save'),
    initialValue: initial,
    previewText: previewText,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (onChanged, onSubmitted) => PersianDatePicker(
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
      isJalali: isJalali,
      persianDateTimeStyle: persianDateTimeStyle,
      yearLabelText: yearLabelText,
      monthLabelText: monthLabelText,
      dayLabelText: dayLabelText,
      persianDigits: persianDigits,
      monthNames: monthNames,
      textDirection: direction,
      autofocus: true,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    ),
  );
}

void _checkMonthNames(List<String>? monthNames) {
  if (monthNames != null && monthNames.length != 12) {
    throw ArgumentError.value(monthNames, 'monthNames', 'must have 12 names');
  }
}

/// The date wheels of [showPersianDatePicker], to place inside a page, a form
/// or a bottom sheet.
///
/// ```dart
/// PersianDatePicker(
///   initialDate: birthday,
///   onChanged: (date) => setState(() => birthday = date),
/// )
/// ```
///
/// The options work as in [showPersianDatePicker]. The widget needs a bounded
/// width and has the height of its content.
class PersianDatePicker extends StatefulWidget {
  /// Creates date wheels that report every change to [onChanged].
  const PersianDatePicker({
    super.key,
    required this.onChanged,
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.isJalali = true,
    this.persianDateTimeStyle,
    this.yearLabelText,
    this.monthLabelText,
    this.dayLabelText,
    this.persianDigits = false,
    this.monthNames,
    this.textDirection,
    this.autofocus = false,
    this.onSubmitted,
  });

  /// Called with the new date after every change.
  ///
  /// It is not called for [initialDate], but it is when a new range moves the
  /// selected date.
  final ValueChanged<DateTime> onChanged;

  /// The date the wheels start with, today by default.
  ///
  /// Only read when the widget is created. Give the widget a new key to start
  /// over with another date.
  final DateTime? initialDate;

  /// The first date that can be picked.
  final DateTime? firstDate;

  /// The last date that can be picked.
  final DateTime? lastDate;

  /// Whether to use the Jalali calendar with Persian labels, or the Gregorian
  /// one with English labels.
  final bool isJalali;

  /// The accent color and text styles.
  final PersianDateTimeStyle? persianDateTimeStyle;

  /// The label above the year.
  final String? yearLabelText;

  /// The label above the month.
  final String? monthLabelText;

  /// The label above the day.
  final String? dayLabelText;

  /// Whether to show ۱۴۰۳ instead of 1403.
  final bool persianDigits;

  /// Twelve names to show instead of month numbers.
  final List<String>? monthNames;

  /// The direction of the labels, by default the one of the calendar.
  final TextDirection? textDirection;

  /// Whether the year wheel takes the keyboard focus at the start.
  final bool autofocus;

  /// Called when the person presses Enter on a wheel.
  final VoidCallback? onSubmitted;

  @override
  State<PersianDatePicker> createState() => _PersianDatePickerState();
}

class _PersianDatePickerState extends State<PersianDatePicker> {
  late DateSelection _selection = _createSelection(widget.initialDate);

  DateSelection _createSelection(DateTime? date) => DateSelection(
    isJalali: widget.isJalali,
    initialDate: date,
    firstDate: widget.firstDate,
    lastDate: widget.lastDate,
  );

  @override
  void didUpdateWidget(PersianDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _selection.dateTime;
    final next = _createSelection(before);
    // Compared by day, because a limit such as DateTime.now() is another moment
    // in every build.
    if (next.hasSameRange(_selection)) return;

    _selection = next;
    final after = _selection.dateTime;
    if (after != before) {
      // The parent is building right now, so it cannot take the news yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChanged(after);
      });
    }
  }

  void _change(VoidCallback change) {
    setState(change);
    widget.onChanged(_selection.dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final isJalali = widget.isJalali;
    final monthNames = widget.monthNames;
    _checkMonthNames(monthNames);

    String formatNumber(int value) =>
        formatDigits('$value', persian: widget.persianDigits);

    return WheelRow(
      // Both calendars have months from 1 to 12, so the wheels would stay on the
      // numbers of the other one.
      key: ValueKey(isJalali),
      style: widget.persianDateTimeStyle,
      separator: '/',
      textDirection:
          widget.textDirection ??
          (isJalali ? TextDirection.rtl : TextDirection.ltr),
      autofocus: widget.autofocus,
      onSubmitted: widget.onSubmitted,
      columns: [
        WheelColumn(
          label: widget.yearLabelText ?? (isJalali ? 'سال' : 'Year'),
          value: _selection.year,
          minValue: _selection.first.year,
          maxValue: _selection.last.year,
          loop: false,
          flex: 4,
          formatNumber: formatNumber,
          onChanged: (value) => _change(() => _selection.year = value),
        ),
        WheelColumn(
          label: widget.monthLabelText ?? (isJalali ? 'ماه' : 'Month'),
          value: _selection.month,
          minValue: _selection.minMonth,
          maxValue: _selection.maxMonth,
          // At an edge of the range the months stop, so the wheel never shows
          // January next to a December that cannot be picked.
          loop: _selection.hasAllMonths,
          flex: monthNames == null ? 3 : 5,
          formatNumber: monthNames == null
              ? formatNumber
              : (value) => monthNames[value - 1],
          onChanged: (value) => _change(() => _selection.month = value),
        ),
        WheelColumn(
          label: widget.dayLabelText ?? (isJalali ? 'روز' : 'Day'),
          value: _selection.day,
          minValue: _selection.minDay,
          maxValue: _selection.maxDay,
          loop: _selection.hasAllDays,
          flex: 3,
          formatNumber: formatNumber,
          onChanged: (value) => _change(() => _selection.day = value),
        ),
      ],
    );
  }
}
