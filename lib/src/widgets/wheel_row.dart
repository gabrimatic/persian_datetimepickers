import 'package:material_ui/material_ui.dart';

import '../style/style.dart';
import 'number_wheel.dart';

/// One labelled wheel of a [WheelRow].
class WheelColumn {
  const WheelColumn({
    required this.label,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.formatNumber,
    required this.onChanged,
    this.step = 1,
    this.loop = true,
    this.flex = 1,
  });

  final String label;
  final int value;
  final int minValue;
  final int maxValue;
  final String Function(int value) formatNumber;
  final ValueChanged<int> onChanged;
  final int step;
  final bool loop;

  /// The share of the width, so four digits get more room than two.
  final int flex;
}

/// The wheels of a picker side by side, with their labels and a separator.
class WheelRow extends StatelessWidget {
  const WheelRow({
    super.key,
    required this.columns,
    required this.separator,
    required this.style,
    required this.textDirection,
    required this.autofocus,
    required this.onSubmitted,
  });

  final List<WheelColumn> columns;
  final String separator;
  final PersianDateTimeStyle? style;

  /// The direction of the labels. The wheels themselves always go from left to
  /// right, as dates and times do in Persian too.
  final TextDirection textDirection;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final style = resolvePickerStyle(context, this.style);
    final itemExtent = NumberWheel.itemExtentOf(context);
    final selectedTextStyle =
        (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
            .copyWith(color: style.color);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (index, column) in columns.indexed) ...[
            if (index > 0)
              SizedBox(
                height: itemExtent * NumberWheel.visibleItems,
                child: ExcludeSemantics(
                  child: Center(
                    child: Text(separator, style: style.numbersStyle),
                  ),
                ),
              ),
            Expanded(
              flex: column.flex,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // The wheel reads the label itself.
                  ExcludeSemantics(
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.5,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          column.label,
                          style: style.titleStyle,
                          textDirection: textDirection,
                        ),
                      ),
                    ),
                  ),
                  NumberWheel(
                    key: ValueKey((
                      index,
                      column.minValue,
                      column.maxValue,
                      column.step,
                      column.loop,
                      itemExtent,
                    )),
                    label: column.label,
                    value: column.value,
                    minValue: column.minValue,
                    maxValue: column.maxValue,
                    step: column.step,
                    itemExtent: itemExtent,
                    loop: column.loop,
                    formatNumber: column.formatNumber,
                    textDirection: textDirection,
                    textStyle: style.numbersStyle,
                    selectedTextStyle: selectedTextStyle,
                    autofocus: autofocus && index == 0,
                    onChanged: column.onChanged,
                    onSubmitted: onSubmitted,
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
