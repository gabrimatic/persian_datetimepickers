import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import '../utils/digits.dart';
import '../widgets/picker_dialog.dart';
import '../widgets/wheel_row.dart';

/// Shows a 24-hour time picker dialog and returns the picked time, or null
/// when the person cancels.
///
/// Labels are Persian, or English when [isJalali] is false. [initialTime]
/// defaults to the current time. [persianDigits] shows ۱۶ instead of 16.
///
/// [minuteInterval] offers only every so many minutes, for example 15, and has
/// to divide 60. [initialTime] is rounded down to it.
///
/// [textDirection] changes the direction of the dialog. [barrierDismissible],
/// [useRootNavigator] and [routeSettings] work as in [showDialog].
///
/// To show the wheels inside a page or a bottom sheet, use
/// [PersianTimePicker].
Future<TimeOfDay?> showPersianTimePicker({
  required BuildContext context,
  TimeOfDay? initialTime,
  bool isJalali = true,
  PersianDateTimeStyle? persianDateTimeStyle,
  String? titleText,
  String? hourLabelText,
  String? minuteLabelText,
  String? cancelText,
  String? saveText,
  bool persianDigits = false,
  int minuteInterval = 1,
  TextDirection? textDirection,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) async {
  final initial = _roundDown(initialTime ?? TimeOfDay.now(), minuteInterval);
  final direction =
      textDirection ?? (isJalali ? TextDirection.rtl : TextDirection.ltr);

  return showPickerDialog<TimeOfDay>(
    context: context,
    textDirection: direction,
    style: persianDateTimeStyle,
    titleText: titleText ?? (isJalali ? 'انتخاب ساعت' : 'Pick a time'),
    cancelText: cancelText ?? (isJalali ? 'لغو' : 'Cancel'),
    saveText: saveText ?? (isJalali ? 'ثبت' : 'Save'),
    initialValue: initial,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (onChanged, onSubmitted) => PersianTimePicker(
      initialTime: initial,
      isJalali: isJalali,
      persianDateTimeStyle: persianDateTimeStyle,
      hourLabelText: hourLabelText,
      minuteLabelText: minuteLabelText,
      persianDigits: persianDigits,
      minuteInterval: minuteInterval,
      textDirection: direction,
      autofocus: true,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
    ),
  );
}

TimeOfDay _roundDown(TimeOfDay time, int minuteInterval) {
  if (minuteInterval < 1 || 60 % minuteInterval != 0) {
    throw ArgumentError.value(
      minuteInterval,
      'minuteInterval',
      'must divide 60',
    );
  }
  return time.replacing(minute: time.minute - time.minute % minuteInterval);
}

/// The time wheels of [showPersianTimePicker], to place inside a page, a form
/// or a bottom sheet.
///
/// The options work as in [showPersianTimePicker]. The widget needs a bounded
/// width and has the height of its content.
class PersianTimePicker extends StatefulWidget {
  /// Creates time wheels that report every change to [onChanged].
  const PersianTimePicker({
    super.key,
    required this.onChanged,
    this.initialTime,
    this.isJalali = true,
    this.persianDateTimeStyle,
    this.hourLabelText,
    this.minuteLabelText,
    this.persianDigits = false,
    this.minuteInterval = 1,
    this.textDirection,
    this.autofocus = false,
    this.onSubmitted,
  });

  /// Called with the new time after every change, but not for [initialTime].
  final ValueChanged<TimeOfDay> onChanged;

  /// The time the wheels start with, now by default.
  ///
  /// Only read when the widget is created. Give the widget a new key to start
  /// over with another time.
  final TimeOfDay? initialTime;

  /// Whether the labels are Persian or English.
  final bool isJalali;

  /// The accent color and text styles.
  final PersianDateTimeStyle? persianDateTimeStyle;

  /// The label above the hour.
  final String? hourLabelText;

  /// The label above the minute.
  final String? minuteLabelText;

  /// Whether to show ۱۶ instead of 16.
  final bool persianDigits;

  /// The distance from one minute to the next. It has to divide 60.
  final int minuteInterval;

  /// The direction of the labels, by default the one of their language.
  final TextDirection? textDirection;

  /// Whether the hour wheel takes the keyboard focus at the start.
  final bool autofocus;

  /// Called when the person presses Enter on a wheel.
  final VoidCallback? onSubmitted;

  @override
  State<PersianTimePicker> createState() => _PersianTimePickerState();
}

class _PersianTimePickerState extends State<PersianTimePicker> {
  late TimeOfDay _time = _roundDown(
    widget.initialTime ?? TimeOfDay.now(),
    widget.minuteInterval,
  );

  @override
  void didUpdateWidget(PersianTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.minuteInterval == oldWidget.minuteInterval) return;

    final rounded = _roundDown(_time, widget.minuteInterval);
    if (rounded != _time) {
      _time = rounded;
      // The parent is building right now, so it cannot take the news yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onChanged(rounded);
      });
    }
  }

  void _change(TimeOfDay time) {
    setState(() => _time = time);
    widget.onChanged(time);
  }

  @override
  Widget build(BuildContext context) {
    final isJalali = widget.isJalali;

    String formatNumber(int value) =>
        formatDigits('$value'.padLeft(2, '0'), persian: widget.persianDigits);

    return WheelRow(
      style: widget.persianDateTimeStyle,
      separator: ':',
      textDirection:
          widget.textDirection ??
          (isJalali ? TextDirection.rtl : TextDirection.ltr),
      autofocus: widget.autofocus,
      onSubmitted: widget.onSubmitted,
      columns: [
        WheelColumn(
          label: widget.hourLabelText ?? (isJalali ? 'ساعت' : 'Hour'),
          value: _time.hour,
          minValue: 0,
          maxValue: 23,
          formatNumber: formatNumber,
          onChanged: (value) => _change(_time.replacing(hour: value)),
        ),
        WheelColumn(
          label: widget.minuteLabelText ?? (isJalali ? 'دقیقه' : 'Minute'),
          value: _time.minute,
          minValue: 0,
          maxValue: 60 - widget.minuteInterval,
          step: widget.minuteInterval,
          formatNumber: formatNumber,
          onChanged: (value) => _change(_time.replacing(minute: value)),
        ),
      ],
    );
  }
}
