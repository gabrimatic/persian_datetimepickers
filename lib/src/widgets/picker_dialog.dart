import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../style/style.dart';

/// Builds the picker inside the dialog.
typedef PickerBuilder<T> =
    Widget Function(ValueChanged<T> onChanged, VoidCallback onSubmitted);

/// Shows the dialog shared by the date and time pickers.
///
/// It returns the last value [builder]'s picker reported, [initialValue] when
/// there was none, or null when the person cancels.
Future<T?> showPickerDialog<T extends Object>({
  required BuildContext context,
  required TextDirection textDirection,
  required PersianDateTimeStyle? style,
  required String titleText,
  required String cancelText,
  required String saveText,
  required T initialValue,
  required PickerBuilder<T> builder,
  required bool barrierDismissible,
  required bool useRootNavigator,
  required RouteSettings? routeSettings,
  String Function(T value)? previewText,
}) {
  final dialog = _PickerDialog<T>(
    textDirection: textDirection,
    style: style,
    titleText: titleText,
    cancelText: cancelText,
    saveText: saveText,
    initialValue: initialValue,
    builder: builder,
    previewText: previewText,
  );

  // Read here, because the dialog opens outside of the pages of the app.
  final font = DefaultTextStyle.of(context).style;
  Widget build(BuildContext context) => Theme(
    data: pickerThemeOf(context, font: font),
    child: dialog,
  );

  if (Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) !=
      null) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      builder: build,
    );
  }

  // The app is not a MaterialApp, for example a CupertinoApp, so the dialog
  // brings the Material texts it needs.
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: cancelText,
    barrierColor: Colors.black54,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    pageBuilder: (context, _, _) => Localizations.override(
      context: context,
      delegates: const [_MaterialTextsDelegate()],
      child: SafeArea(child: Builder(builder: build)),
    ),
    transitionBuilder: (context, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

/// The English Material texts for every language. The dialog shows none of
/// them, but its widgets ask for them, and the delegate of Flutter only
/// supports English apps.
class _MaterialTextsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialTextsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      SynchronousFuture(const DefaultMaterialLocalizations());

  @override
  bool shouldReload(_MaterialTextsDelegate old) => false;
}

class _PickerDialog<T extends Object> extends StatefulWidget {
  const _PickerDialog({
    required this.textDirection,
    required this.style,
    required this.titleText,
    required this.cancelText,
    required this.saveText,
    required this.initialValue,
    required this.builder,
    required this.previewText,
  });

  final TextDirection textDirection;
  final PersianDateTimeStyle? style;
  final String titleText;
  final String cancelText;
  final String saveText;
  final T initialValue;
  final PickerBuilder<T> builder;
  final String Function(T value)? previewText;

  @override
  State<_PickerDialog<T>> createState() => _PickerDialogState<T>();
}

class _PickerDialogState<T extends Object> extends State<_PickerDialog<T>> {
  late T _value = widget.initialValue;

  void _close([T? result]) {
    // A second tap while the dialog closes would pop the page below it.
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      Navigator.of(context).pop(result);
    }
  }

  void _save() => _close(_value);

  @override
  Widget build(BuildContext context) {
    // Resolved here and not by the caller, so an open dialog follows the app
    // when it switches between light and dark.
    final style = resolvePickerStyle(context, widget.style);
    final previewText = widget.previewText;

    return Directionality(
      textDirection: widget.textDirection,
      child: AlertDialog(
        semanticLabel: widget.titleText,
        // Keeps everything reachable on very small screens with large text.
        scrollable: true,
        title: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.5,
          child: Text(
            widget.titleText,
            style: style.headingStyle,
            textAlign: TextAlign.center,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.builder((value) => setState(() => _value = value), _save),
            if (previewText != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  previewText(_value),
                  style: style.numbersStyle,
                  textAlign: TextAlign.center,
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
            onPressed: _save,
            child: Text(widget.saveText, style: style.saveButtonTextStyle),
          ),
        ],
      ),
    );
  }
}
