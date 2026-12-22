import 'package:material_ui/material_ui.dart';

/// Colors and text styles of the picker dialogs.
///
/// A text style without a color follows the app theme, so it stays readable in
/// light and dark mode.
class PersianDateTimeStyle {
  /// The accent color used by the number pickers.
  ///
  /// Dialogs opened without a style use the app secondary color.
  ///
  /// Set the secondary color like this:
  /// ```dart
  /// final themeData = ThemeData();
  /// MaterialApp(
  ///   home: const PersianDatePickersExample(),
  ///   theme: themeData.copyWith(
  ///     colorScheme: themeData.colorScheme.copyWith(
  ///       secondary: Colors.purple,
  ///     ),
  ///   ),
  /// );
  /// ```
  final Color color;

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
    this.color = Colors.blue,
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
      color: color ?? this.color,
      headingStyle: headingStyle ?? this.headingStyle,
      titleStyle: titleStyle ?? this.titleStyle,
      numbersStyle: numbersStyle ?? this.numbersStyle,
      saveButtonTextStyle: saveButtonTextStyle ?? this.saveButtonTextStyle,
      cancelButtonTextStyle:
          cancelButtonTextStyle ?? this.cancelButtonTextStyle,
    );
  }
}
