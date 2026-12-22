import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import '../utils/utils.dart';
import '../widgets/picker_dialog.dart';

/// Shows a numeric 24-hour time picker and returns the picked time, or null
/// when the user cancels.
///
/// Labels are Persian, or English when [isJalali] is false. [initialTime]
/// defaults to the current time.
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
}) async {
  var selected = initialTime ?? TimeOfDay.now();

  return showPickerDialog<TimeOfDay>(
    context: context,
    textDirection: isJalali ? TextDirection.rtl : TextDirection.ltr,
    style: resolvePickerStyle(context, persianDateTimeStyle),
    titleText: titleText ?? (isJalali ? 'انتخاب ساعت' : 'Pick a time'),
    cancelText: cancelText ?? (isJalali ? 'لغو' : 'Cancel'),
    saveText: saveText ?? (isJalali ? 'ثبت' : 'Save'),
    separator: ':',
    columns: () => [
      PickerColumn(
        label: hourLabelText ?? (isJalali ? 'ساعت' : 'Hour'),
        value: selected.hour,
        minValue: 0,
        maxValue: 23,
        loop: true,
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
    onSave: () => selected,
  );
}
