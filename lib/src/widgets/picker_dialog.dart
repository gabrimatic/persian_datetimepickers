import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import '../utils/digits.dart';
import '../utils/utils.dart';
import 'number_wheel.dart';

/// One labelled wheel of a picker dialog.
class PickerColumn {
  const PickerColumn({
    required this.label,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.onChanged,
    this.loop = true,
    this.flex = 1,
  });

  final String label;
  final int value;
  final int minValue;
  final int maxValue;
  final ValueChanged<int> onChanged;
  final bool loop;

  /// The share of the width, so four digits get more room than two.
  final int flex;
}

/// Shows the dialog shared by the date and time pickers.
///
/// [columns], [selected] and [previewText] are read again after every change,
/// because one value can move the range of another. The dialog returns
/// [selected], or null when the user cancels.
Future<T?> showPickerDialog<T extends Object>({
  required BuildContext context,
  required TextDirection textDirection,
  required PersianDateTimeStyle? style,
  required String titleText,
  required String cancelText,
  required String saveText,
  required String separator,
  required bool persianDigits,
  required bool barrierDismissible,
  required bool useRootNavigator,
  required List<PickerColumn> Function() columns,
  required T Function() selected,
  String Function(T value)? previewText,
}) {
  final dialog = _PickerDialog<T>(
    textDirection: textDirection,
    style: style,
    titleText: titleText,
    cancelText: cancelText,
    saveText: saveText,
    separator: separator,
    formatNumber: (value) =>
        persianDigits ? toPersianDigits('$value') : '$value',
    columns: columns,
    selected: selected,
    previewText: previewText,
  );

  if (Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) !=
      null) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      builder: (context) => dialog,
    );
  }

  // The app is not a MaterialApp, for example a CupertinoApp, so the dialog
  // brings the Material pieces it needs.
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: cancelText,
    barrierColor: Colors.black54,
    useRootNavigator: useRootNavigator,
    pageBuilder: (context, _, _) => Localizations.override(
      context: context,
      delegates: const [DefaultMaterialLocalizations.delegate],
      child: Theme(
        data: ThemeData(brightness: MediaQuery.platformBrightnessOf(context)),
        child: SafeArea(child: dialog),
      ),
    ),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

class _PickerDialog<T extends Object> extends StatefulWidget {
  const _PickerDialog({
    required this.textDirection,
    required this.style,
    required this.titleText,
    required this.cancelText,
    required this.saveText,
    required this.separator,
    required this.formatNumber,
    required this.columns,
    required this.selected,
    required this.previewText,
  });

  final TextDirection textDirection;
  final PersianDateTimeStyle? style;
  final String titleText;
  final String cancelText;
  final String saveText;
  final String separator;
  final String Function(int value) formatNumber;
  final List<PickerColumn> Function() columns;
  final T Function() selected;
  final String Function(T value)? previewText;

  @override
  State<_PickerDialog<T>> createState() => _PickerDialogState<T>();
}

class _PickerDialogState<T extends Object> extends State<_PickerDialog<T>> {
  void _close([T? result]) {
    // A second tap while the dialog closes would pop the page below it.
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Resolved here and not by the caller, so an open dialog follows the app
    // when it switches between light and dark.
    final style = resolvePickerStyle(context, widget.style);
    final previewText = widget.previewText;

    return Directionality(
      textDirection: widget.textDirection,
      child: AlertDialog(
        // Keeps the dialog usable on short screens, such as a phone in
        // landscape.
        scrollable: true,
        title: Text(
          widget.titleText,
          style: style.headingStyle,
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildWheels(context, style),
            if (previewText != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    previewText(widget.selected()),
                    style: style.numbersStyle,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _close,
            child: Text(widget.cancelText, style: style.cancelButtonTextStyle),
          ),
          TextButton(
            onPressed: () => _close(widget.selected()),
            child: Text(widget.saveText, style: style.saveButtonTextStyle),
          ),
        ],
      ),
    );
  }

  Widget _buildWheels(BuildContext context, PersianDateTimeStyle style) {
    final itemExtent = NumberWheel.itemExtentOf(context);
    final selectedTextStyle =
        (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
            .copyWith(color: style.color);

    // Dates and times read from left to right in Persian too.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (index, column) in widget.columns().indexed) ...[
            if (index > 0)
              SizedBox(
                height: itemExtent * NumberWheel.visibleItems,
                child: ExcludeSemantics(
                  child: Center(
                    child: Text(widget.separator, style: style.numbersStyle),
                  ),
                ),
              ),
            Expanded(
              flex: column.flex,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(column.label, style: style.titleStyle),
                    ),
                  ),
                  NumberWheel(
                    key: ValueKey((
                      index,
                      column.minValue,
                      column.maxValue,
                      itemExtent,
                    )),
                    label: column.label,
                    value: column.value,
                    minValue: column.minValue,
                    maxValue: column.maxValue,
                    itemExtent: itemExtent,
                    loop: column.loop,
                    formatNumber: widget.formatNumber,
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
    );
  }
}
