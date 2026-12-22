import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A vertical wheel that picks an integer between [minValue] and [maxValue].
///
/// The wheel reads [value] once, when it is created. Give it a key made from
/// its range, so a new range starts a new wheel at the right position.
class NumberWheel extends StatefulWidget {
  const NumberWheel({
    super.key,
    required this.label,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.textStyle,
    required this.selectedTextStyle,
    required this.onChanged,
    this.loop = false,
  }) : assert(minValue <= value && value <= maxValue);

  /// What the number means, for screen readers.
  final String label;
  final int value;
  final int minValue;
  final int maxValue;
  final TextStyle textStyle;
  final TextStyle selectedTextStyle;
  final ValueChanged<int> onChanged;

  /// Whether the wheel continues at [minValue] after [maxValue].
  final bool loop;

  @override
  State<NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<NumberWheel> {
  static const _visibleItems = 3;
  static const _baseItemExtent = 50.0;

  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: widget.value - widget.minValue);
  bool _focused = false;

  int get _count => widget.maxValue - widget.minValue + 1;

  // A single value has nothing to loop through.
  bool get _loop => widget.loop && _count > 1;

  int _valueAt(int index) => widget.minValue + index % _count;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _moveBy(int delta) {
    if (!_controller.hasClients) return;

    var target = _controller.selectedItem + delta;
    if (!_loop) target = target.clamp(0, _count - 1);
    if (target == _controller.selectedItem) return;

    _controller.animateToItem(
      target,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    );
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;

    final delta = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    if (delta == 0) return KeyEventResult.ignored;

    _moveBy(delta);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    // Larger text gets taller rows, up to a height that still fits a phone.
    final itemExtent = MediaQuery.textScalerOf(
      context,
    ).scale(_baseItemExtent).clamp(_baseItemExtent, _baseItemExtent * 1.6);
    final height = itemExtent * _visibleItems;
    final value = widget.value;
    final canDecrease = _loop || value > widget.minValue;
    final canIncrease = _loop || value < widget.maxValue;

    return Semantics(
      label: widget.label,
      value: '$value',
      decreasedValue: canDecrease
          ? '${_valueAt(value - widget.minValue - 1)}'
          : null,
      increasedValue: canIncrease
          ? '${_valueAt(value - widget.minValue + 1)}'
          : null,
      onDecrease: canDecrease ? () => _moveBy(-1) : null,
      onIncrease: canIncrease ? () => _moveBy(1) : null,
      excludeSemantics: true,
      child: Focus(
        onKeyEvent: _onKeyEvent,
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: GestureDetector(
          onTapUp: (details) => _moveBy(
            ((details.localPosition.dy - height / 2) / itemExtent).round(),
          ),
          child: SizedBox(
            width: 100,
            height: height,
            child: Stack(
              children: [
                ScrollConfiguration(
                  // Flutter leaves the mouse out of the drag devices, which
                  // would make the wheel feel stuck on web and desktop.
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: PointerDeviceKind.values.toSet(),
                    scrollbars: false,
                    overscroll: false,
                  ),
                  child: ListWheelScrollView.useDelegate(
                    controller: _controller,
                    physics: const FixedExtentScrollPhysics(),
                    itemExtent: itemExtent,
                    // Large enough to look flat.
                    diameterRatio: 100,
                    onSelectedItemChanged: (index) {
                      HapticFeedback.selectionClick();
                      widget.onChanged(_valueAt(index));
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: _loop ? null : _count,
                      builder: (context, index) {
                        final itemValue = _valueAt(index);
                        return Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$itemValue',
                              style: itemValue == value
                                  ? widget.selectedTextStyle
                                  : widget.textStyle,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (_focused &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional)
                  Center(
                    child: IgnorePointer(
                      child: Container(
                        height: itemExtent,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color:
                                widget.selectedTextStyle.color ??
                                const Color(0xff000000),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
