import 'package:shamsi_date/shamsi_date.dart';

/// The date a picker shows, and the range it may move in.
class DateSelection {
  /// Throws an [ArgumentError] when [firstDate] is after [lastDate].
  factory DateSelection({
    required bool isJalali,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    final first = CalendarDate.fromDateTime(
      firstDate ?? (isJalali ? Jalali(1300).toDateTime() : DateTime(1900)),
      isJalali: isJalali,
    );
    final last = CalendarDate.fromDateTime(
      lastDate ??
          (isJalali
              ? Jalali(1500, 12, 29).toDateTime()
              : DateTime(2100, 12, 31)),
      isJalali: isJalali,
    );

    if (first.compareTo(last) > 0) {
      throw ArgumentError.value(
        firstDate,
        'firstDate',
        'must be on or before lastDate',
      );
    }

    return DateSelection._(
      isJalali,
      first,
      last,
      CalendarDate.fromDateTime(
        initialDate ?? DateTime.now(),
        isJalali: isJalali,
      ),
    );
  }

  DateSelection._(this.isJalali, this.first, this.last, CalendarDate initial) {
    // Not remembered beyond the range: a month the person never saw must not
    // come back when they change the year.
    _wanted = _selected = _clamp(initial);
  }

  final bool isJalali;
  final CalendarDate first;
  final CalendarDate last;

  /// What the person asked for, before it is moved into the range. Scrolling
  /// from January 31 past February keeps the 31 for the months that have it.
  late CalendarDate _wanted;
  late CalendarDate _selected;

  int get year => _selected.year;
  int get month => _selected.month;
  int get day => _selected.day;

  set year(int value) =>
      _select(CalendarDate(value, _wanted.month, _wanted.day));

  set month(int value) => _select(CalendarDate(year, value, _wanted.day));

  set day(int value) => _select(CalendarDate(year, month, value));

  /// The selected date at the start of the day.
  DateTime get dateTime => isJalali
      ? Jalali(year, month, day).toDateTime()
      : DateTime(year, month, day);

  int get minMonth => _minMonth(year);
  int get maxMonth => _maxMonth(year);
  int get minDay => _minDay(year, month);
  int get maxDay => _maxDay(year, month);

  /// Whether the range leaves out no month of the selected year.
  bool get hasAllMonths => minMonth == 1 && maxMonth == 12;

  /// Whether the range leaves out no day of the selected month.
  bool get hasAllDays => minDay == 1 && maxDay == _daysInMonth(year, month);

  /// Whether [other] has the same calendar and the same first and last day.
  bool hasSameRange(DateSelection other) =>
      isJalali == other.isJalali &&
      first.compareTo(other.first) == 0 &&
      last.compareTo(other.last) == 0;

  void _select(CalendarDate date) {
    _wanted = date;
    _selected = _clamp(date);
  }

  CalendarDate _clamp(CalendarDate date) {
    final year = date.year.clamp(first.year, last.year);
    final month = date.month.clamp(_minMonth(year), _maxMonth(year));
    final day = date.day.clamp(_minDay(year, month), _maxDay(year, month));
    return CalendarDate(year, month, day);
  }

  int _minMonth(int year) => year == first.year ? first.month : 1;

  int _maxMonth(int year) => year == last.year ? last.month : 12;

  int _minDay(int year, int month) =>
      year == first.year && month == first.month ? first.day : 1;

  int _maxDay(int year, int month) => year == last.year && month == last.month
      ? last.day
      : _daysInMonth(year, month);

  int _daysInMonth(int year, int month) => isJalali
      ? Jalali(year, month).monthLength
      : DateTime(year, month + 1, 0).day;
}

/// A year, month and day in one of the two calendars.
class CalendarDate implements Comparable<CalendarDate> {
  const CalendarDate(this.year, this.month, this.day);

  factory CalendarDate.fromDateTime(DateTime date, {required bool isJalali}) {
    if (!isJalali) return CalendarDate(date.year, date.month, date.day);

    // Dates like DateTime(9999) are a common way to say "no limit", but the
    // Jalali calendar can only be computed for a part of them.
    final day = DateTime.utc(date.year, date.month, date.day);
    final jalali = day.isBefore(Jalali.min.toUtcDateTime())
        ? Jalali.min
        : day.isAfter(Jalali.max.toUtcDateTime())
        ? Jalali.max
        : Jalali.fromDateTime(date);
    return CalendarDate(jalali.year, jalali.month, jalali.day);
  }

  final int year;
  final int month;
  final int day;

  @override
  int compareTo(CalendarDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }
}
