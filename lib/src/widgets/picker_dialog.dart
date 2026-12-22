import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import 'number_wheel.dart';

/// One labelled wheel of a picker dialog.
class PickerColumn {
  const PickerColumn({
    required this.label,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
    this.loop = false,
  });

  final String label;
  final int value;
  final int minValue;
  final int maxValue;
  final ValueChanged<int> onChanged;
  final bool loop;
}

/// Shows the dialog shared by the date and time pickers.
///
/// [columns] is read again after every change, because one value can move the
/// range of another. The dialog returns the result of [onSave], or null when
/// the user cancels.
Future<T?> showPickerDialog<T>({
  required BuildContext context,
  required TextDirection textDirection,
  required PersianDateTimeStyle style,
  required String titleText,
  required String cancelText,
  required String saveText,
  required String separator,
  required List<PickerColumn> Function() columns,
  required T Function() onSave,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) {
      final selectedTextStyle =
          (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
              .copyWith(color: style.color);

      return Directionality(
        textDirection: textDirection,
        child: AlertDialog(
          // Keeps the dialog usable on short screens, such as a phone in
          // landscape.
          scrollable: true,
          title: Text(
            titleText,
            style: style.headingStyle,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(cancelText, style: style.cancelButtonTextStyle),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(onSave()),
              child: Text(saveText, style: style.saveButtonTextStyle),
            ),
          ],
          content: StatefulBuilder(
            builder: (context, setState) => Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  for (final (index, column) in columns().indexed) ...[
                    if (index > 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 28),
                        child: Text(separator, style: style.numbersStyle),
                      ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Text(column.label, style: style.titleStyle),
                          ),
                          NumberWheel(
                            key: ValueKey((
                              index,
                              column.minValue,
                              column.maxValue,
                            )),
                            label: column.label,
                            value: column.value,
                            minValue: column.minValue,
                            maxValue: column.maxValue,
                            loop: column.loop,
                            textStyle: style.numbersStyle,
                            selectedTextStyle: selectedTextStyle,
                            onChanged: (value) =>
                                setState(() => column.onChanged(value)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
