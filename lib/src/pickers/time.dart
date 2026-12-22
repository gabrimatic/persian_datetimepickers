import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import '../widgets/picker_dialog.dart';

/// Shows a numeric 24-hour time picker and returns the picked time, or null
/// when the user cancels.
///
/// Labels are Persian, or English when [isJalali] is false. [initialTime]
/// defaults to the current time. [persianDigits] shows ۱۶ instead of 16.
///
/// [barrierDismissible] and [useRootNavigator] work as in [showDialog].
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
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) async {
  var selected = initialTime ?? TimeOfDay.now();

  return showPickerDialog<TimeOfDay>(
    context: context,
    textDirection: isJalali ? TextDirection.rtl : TextDirection.ltr,
    style: persianDateTimeStyle,
    titleText: titleText ?? (isJalali ? 'انتخاب ساعت' : 'Pick a time'),
    cancelText: cancelText ?? (isJalali ? 'لغو' : 'Cancel'),
    saveText: saveText ?? (isJalali ? 'ثبت' : 'Save'),
    separator: ':',
    persianDigits: persianDigits,
    barrierDismissible: barrierDismissible,
    useRootNavigator: useRootNavigator,
    columns: () => [
      PickerColumn(
        label: hourLabelText ?? (isJalali ? 'ساعت' : 'Hour'),
        value: selected.hour,
        minValue: 0,
        maxValue: 23,
        onChanged: (value) => selected = selected.replacing(hour: value),
      ),
      PickerColumn(
        label: minuteLabelText ?? (isJalali ? 'دقیقه' : 'Minute'),
        value: selected.minute,
        minValue: 0,
        maxValue: 59,
        onChanged: (value) => selected = selected.replacing(minute: value),
      ),
    ],
    selected: () => selected,
  );
}
