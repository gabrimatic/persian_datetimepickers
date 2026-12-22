import 'package:material_ui/material_ui.dart';

import '../style/style.dart';

/// Fills in what [style] leaves open from the ambient theme.
///
/// Without a [style], the accent is the theme's secondary color. Text styles
/// without a color use the theme's on-surface color, and the save button uses
/// the accent, so dialogs stay readable in light and dark mode.
PersianDateTimeStyle resolvePickerStyle(
  BuildContext context,
  PersianDateTimeStyle? style,
) {
  final colorScheme = Theme.of(context).colorScheme;
  final base = style ?? PersianDateTimeStyle(color: colorScheme.secondary);

  TextStyle withColor(TextStyle textStyle, Color color) =>
      textStyle.color == null && textStyle.foreground == null
      ? textStyle.copyWith(color: color)
      : textStyle;

  return base.copyWith(
    headingStyle: withColor(base.headingStyle, colorScheme.onSurface),
    titleStyle: withColor(base.titleStyle, colorScheme.onSurface),
    numbersStyle: withColor(base.numbersStyle, colorScheme.onSurface),
    cancelButtonTextStyle: withColor(
      base.cancelButtonTextStyle,
      colorScheme.onSurface,
    ),
    saveButtonTextStyle: withColor(base.saveButtonTextStyle, base.color),
  );
}
