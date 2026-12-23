import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Colors and text styles of the pickers.
///
/// A text style without a color follows the app theme, so it stays readable in
/// light and dark mode.
class PersianDateTimeStyle {
  /// The accent color: the selected numbers and the save button.
  ///
  /// Left out, the pickers use the secondary color of the app theme.
  Color get color => _color ?? Colors.blue;
  final Color? _color;

  /// The main title text style.
  final TextStyle headingStyle;

  /// The label text style above each number picker.
  final TextStyle titleStyle;

  /// The text style for the unselected numbers and the separators.
  ///
  /// The selected number is painted with [color].
  final TextStyle numbersStyle;

  /// The cancel button text style.
  final TextStyle cancelButtonTextStyle;

  /// The save button text style. Without a color, it uses [color].
  TextStyle saveButtonTextStyle;

  /// Creates a style. Everything left out keeps its default.
  PersianDateTimeStyle({
    this._color,
    this.headingStyle = const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
    this.titleStyle = const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
    this.numbersStyle = const TextStyle(fontSize: 16),
    this.saveButtonTextStyle = const TextStyle(fontSize: 16),
    this.cancelButtonTextStyle = const TextStyle(fontSize: 16),
  });

  /// Changes only the color of [saveButtonTextStyle].
  set saveButtonTextColor(Color color) {
    saveButtonTextStyle = saveButtonTextStyle.copyWith(color: color);
  }

  /// Returns a copy with the given fields replaced.
  PersianDateTimeStyle copyWith({
    Color? color,
    TextStyle? headingStyle,
    TextStyle? titleStyle,
    TextStyle? numbersStyle,
    TextStyle? saveButtonTextStyle,
    TextStyle? cancelButtonTextStyle,
  }) {
    return PersianDateTimeStyle(
      color: color ?? _color,
      headingStyle: headingStyle ?? this.headingStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      numbersStyle: numbersStyle ?? this.numbersStyle,
      saveButtonTextStyle: saveButtonTextStyle ?? this.saveButtonTextStyle,
      cancelButtonTextStyle:
          cancelButtonTextStyle ?? this.cancelButtonTextStyle,
    );
  }
}

/// The theme for the pickers: the one of the app, or outside of a `MaterialApp`
/// one that follows its Cupertino theme and the system.
///
/// [font] is the text style of the app, for a [context] that is not inside of
/// its pages.
ThemeData pickerThemeOf(BuildContext context, {TextStyle? font}) {
  if (context.findAncestorWidgetOfExactType<Theme>() != null) {
    return Theme.of(context);
  }

  final textStyle = font ?? DefaultTextStyle.of(context).style;
  final theme = ThemeData(
    brightness: CupertinoTheme.maybeBrightnessOf(context) ?? Brightness.light,
    fontFamily: textStyle.fontFamily,
    fontFamilyFallback: textStyle.fontFamilyFallback,
  );
  return theme.copyWith(
    colorScheme: theme.colorScheme.copyWith(
      secondary: CupertinoDynamicColor.resolve(
        CupertinoTheme.of(context).primaryColor,
        context,
      ),
    ),
  );
}

/// Fills in what [style] leaves open from the ambient theme.
///
/// Text styles without a color use the theme's on-surface color, and the save
/// button uses the accent, so the pickers stay readable in light and dark mode.
PersianDateTimeStyle resolvePickerStyle(
  BuildContext context,
  PersianDateTimeStyle? style,
) {
  final colorScheme = pickerThemeOf(context).colorScheme;
  final base = style ?? PersianDateTimeStyle();
  final accent = base._color ?? colorScheme.secondary;

  TextStyle withColor(TextStyle textStyle, Color color) =>
      textStyle.color == null && textStyle.foreground == null
      ? textStyle.copyWith(color: color)
      : textStyle;

  return base.copyWith(
    color: accent,
    headingStyle: withColor(base.headingStyle, colorScheme.onSurface),
    titleStyle: withColor(base.titleStyle, colorScheme.onSurface),
    numbersStyle: withColor(base.numbersStyle, colorScheme.onSurface),
    cancelButtonTextStyle: withColor(
      base.cancelButtonTextStyle,
      colorScheme.onSurface,
    ),
    saveButtonTextStyle: withColor(base.saveButtonTextStyle, accent),
  );
}
