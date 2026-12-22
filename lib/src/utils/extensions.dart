import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// Date formatting helpers.
extension PersianTimeDatePickersDateTimeExtension on DateTime {
  /// Converts the DateTime to a Persian date string.
  ///
  /// Example: 1378/05/19
  String toPersianDate() {
    final date = Jalali.fromDateTime(this);
    return '${date.year}/${date.month.toString().addExtraZero}/${date.day.toString().addExtraZero}';
  }

  /// Converts the DateTime to a readable date string.
  ///
  /// Example: شنبه، ۱۶ بهمن ۱۴۰۰
  String toFancyString({bool isJalali = true}) {
    if (isJalali) {
      final date = Jalali.fromDateTime(this).formatter;
      return '${date.wN}، ${date.d} ${date.mN} ${date.yyyy}';
    } else {
      final date = Gregorian.fromDateTime(this).formatter;
      return '${date.wN}, ${date.d} ${date.mN} ${date.yyyy}';
    }
  }
}

/// Time formatting helpers.
extension PersianTimeDatePickersTimeOfDayExtension on TimeOfDay {
  /// Converts the TimeOfDay to an `HH:mm` string.
  ///
  /// Example: 16:05
  String toFancyString() {
    return '${hour.toString().addExtraZero}:${minute.toString().addExtraZero}';
  }
}

/// Number formatting helpers.
extension PersianTimeDatePickersStringExtension on String {
  /// Adds a leading zero when the string has one character.
  ///
  /// Example: '5' becomes '05'.
  String get addExtraZero {
    return length == 1 ? '0$this' : this;
  }
}
