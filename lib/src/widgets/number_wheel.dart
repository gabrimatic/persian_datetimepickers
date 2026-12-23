import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../utils/digits.dart';

/// A vertical wheel that picks an integer from [minValue] to [maxValue].
///
/// The wheel reads [value], the range, [loop] and [itemExtent] once, when it is
/// created. Give it a key made from them, so a change starts a new wheel at the
/// right position.
class NumberWheel extends StatefulWidget {
  const NumberWheel({
    super.key,
    required this.label,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.itemExtent,
    required this.formatNumber,
    required this.textStyle,
    required this.selectedTextStyle,
    required this.onChanged,
    this.onSubmitted,
    this.textDirection,
    this.step = 1,
    this.loop = false,
    this.autofocus = false,
  }) : assert(minValue <= value && value <= maxValue),
       assert((value - minValue) % step == 0);

  /// How many numbers are visible at once.
  static const visibleItems = 3;

  /// The row height for the ambient text and screen size.
  ///
  /// Larger text gets taller rows. A short screen, such as a phone in
  /// landscape, gets shorter ones, so a dialog fits without scrolling.
  static double itemExtentOf(BuildContext context) {
    final extent = MediaQuery.textScalerOf(context).scale(50).clamp(50.0, 80.0);
    final available = (MediaQuery.heightOf(context) - 220) / visibleItems;
    return math.min(extent, math.max(available, 36));
  }

  /// What the number means, for screen readers.
  final String label;
  final int value;
  final int minValue;
  final int maxValue;
  final double itemExtent;
  final String Function(int value) formatNumber;
  final TextStyle textStyle;
  final TextStyle selectedTextStyle;
  final ValueChanged<int> onChanged;

  /// Called when the person presses Enter on the wheel.
  final VoidCallback? onSubmitted;

  /// The direction of [label] and the numbers for screen readers.
  final TextDirection? textDirection;

  /// The distance from one number to the next.
  final int step;

  final bool autofocus;

  /// Whether the wheel continues at [minValue] after [maxValue].
  final bool loop;

  @override
  State<NumberWheel> createState() => _NumberWheelState();
}

class _NumberWheelState extends State<NumberWheel> {
  static const _typingPause = Duration(milliseconds: 1500);
  static const _scrollPause = Duration(milliseconds: 300);

  late final FixedExtentScrollController _controller =
      FixedExtentScrollController(initialItem: _indexOf(widget.value));
  final _focusNode = FocusNode();
  bool _showFocus = false;

  /// Where a tap, a key or the mouse wheel is moving the wheel to.
  ///
  /// The new value is reported when the move starts, so saving right after a
  /// tap keeps it, and a second key press counts from there.
  int? _target;

  bool _movingAtPointerDown = false;

  double _scrolled = 0;
  Duration _scrolledAt = Duration.zero;

  String _typed = '';
  Duration _typedAt = Duration.zero;

  int get _count => (widget.maxValue - widget.minValue) ~/ widget.step + 1;

  // With fewer values than rows, a loop would show the same number twice.
  bool get _loop => widget.loop && _count >= NumberWheel.visibleItems;

  int get _index => _target ?? _controller.selectedItem;

  int _valueAt(int index) => widget.minValue + index % _count * widget.step;

  int _indexOf(int value) => (value - widget.minValue) ~/ widget.step;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _report(int index) {
    final value = _valueAt(index);
    if (value == widget.value) return;

    HapticFeedback.selectionClick();
    widget.onChanged(value);
  }

  void _moveBy(int delta) => _moveTo(_index + delta);

  void _moveTo(int index) {
    final target = _loop ? index : index.clamp(0, _count - 1);
    if (target == _index) return;

    _target = target;
    _report(target);

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToItem(target);
      _target = null;
      return;
    }

    _controller
        .animateToItem(
          target,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
        )
        .whenComplete(() {
          // A newer move took over, or the wheel is gone.
          if (!mounted || _target != target) return;

          // A finger may have stopped the wheel before it arrived.
          _target = null;
          _report(_controller.selectedItem);
        });
  }

  void _moveToValue(int value) {
    var delta = _indexOf(value) - _index % _count;
    if (_loop && delta.abs() > _count / 2) delta -= _count * delta.sign;
    _moveBy(delta);
  }

  void _type(int digit, Duration time) {
    final maxLength = '${widget.maxValue}'.length;
    if (time - _typedAt > _typingPause || _typed.length >= maxLength) {
      _typed = '';
    }
    _typedAt = time;
    _typed += '$digit';

    final value = int.parse(_typed);
    if (value >= widget.minValue &&
        value <= widget.maxValue &&
        (value - widget.minValue) % widget.step == 0) {
      _moveToValue(value);
    } else if (_typed.length >= maxLength) {
      _typed = '';
    }
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;

    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowUp:
        _moveBy(-1);
      case LogicalKeyboardKey.arrowDown:
        _moveBy(1);
      case LogicalKeyboardKey.pageUp:
        _moveBy(-10);
      case LogicalKeyboardKey.pageDown:
        _moveBy(10);
      case LogicalKeyboardKey.home:
        _moveToValue(widget.minValue);
      case LogicalKeyboardKey.end:
        _moveToValue(widget.maxValue);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when widget.onSubmitted != null:
        if (event is KeyDownEvent) widget.onSubmitted!();
      default:
        final digit = digitValue(event.character);
        if (digit == null) return KeyEventResult.ignored;
        _type(digit, event.timeStamp);
    }
    return KeyEventResult.handled;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;

    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      final delta = event.scrollDelta.dy;
      if (delta == 0) return;

      final paused = event.timeStamp - _scrolledAt > _scrollPause;
      _scrolledAt = event.timeStamp;
      if (paused) _scrolled = 0;

      // One mouse notch is one number, however far the platform says it
      // scrolls. That is less than a row on some systems, so the first notch
      // after a pause always counts. The small steps of a trackpad, or of a
      // wheel that keeps turning, add up to a row first.
      final notch =
          delta.abs() >= widget.itemExtent ||
          paused && event.kind == PointerDeviceKind.mouse;
      if (notch) {
        _scrolled = 0;
        _moveBy(delta.sign.toInt());
        return;
      }

      _scrolled += delta;
      if (_scrolled.abs() < widget.itemExtent) return;

      final direction = _scrolled.sign;
      _scrolled -= widget.itemExtent * direction;
      _moveBy(direction.toInt());
    });
  }

  void _onTapUp(TapUpDetails details) {
    _focusNode.requestFocus();

    // The tap only stopped a spinning wheel.
    if (_movingAtPointerDown) return;

    final row = details.localPosition.dy ~/ widget.itemExtent;
    _moveBy(row - NumberWheel.visibleItems ~/ 2);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final canDecrease = _loop || value > widget.minValue;
    final canIncrease = _loop || value < widget.maxValue;
    final index = _indexOf(value);

    return Semantics(
      container: true,
      textDirection: widget.textDirection,
      label: widget.label,
      value: widget.formatNumber(value),
      decreasedValue: canDecrease
          ? widget.formatNumber(_valueAt(index - 1))
          : null,
      increasedValue: canIncrease
          ? widget.formatNumber(_valueAt(index + 1))
          : null,
      onDecrease: canDecrease ? () => _moveBy(-1) : null,
      onIncrease: canIncrease ? () => _moveBy(1) : null,
      excludeSemantics: true,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _onKeyEvent,
        child: FocusableActionDetector(
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          onShowFocusHighlight: (show) => setState(() => _showFocus = show),
          child: GestureDetector(
            onTapUp: _onTapUp,
            child: SizedBox(
              width: 100,
              height: widget.itemExtent * NumberWheel.visibleItems,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _buildWheel(context),
                  if (_showFocus) _buildFocusFrame(),
                  // On top and translucent: it sees a pointer before the wheel
                  // below reacts to it.
                  Listener(
                    behavior: HitTestBehavior.translucent,
                    onPointerDown: (_) => _movingAtPointerDown =
                        _controller.position.isScrollingNotifier.value,
                    onPointerSignal: _onPointerSignal,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWheel(BuildContext context) {
    return ScrollConfiguration(
      // Flutter leaves the mouse out of the drag devices, which would make the
      // wheel feel stuck on web and desktop.
      behavior: ScrollConfiguration.of(context).copyWith(
        dragDevices: PointerDeviceKind.values.toSet(),
        scrollbars: false,
        overscroll: false,
      ),
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        physics: const FixedExtentScrollPhysics(),
        itemExtent: widget.itemExtent,
        // Large enough to look flat.
        diameterRatio: 100,
        onSelectedItemChanged: (index) {
          if (_target == null) _report(index);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: _loop ? null : _count,
          builder: (context, index) {
            final value = _valueAt(index);
            return Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.formatNumber(value),
                  style: value == widget.value
                      ? widget.selectedTextStyle
                      : widget.textStyle,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFocusFrame() {
    return Center(
      child: Container(
        height: widget.itemExtent,
        decoration: BoxDecoration(
          border: Border.all(
            color: widget.selectedTextStyle.color ?? const Color(0xff000000),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
