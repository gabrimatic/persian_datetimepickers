import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';

import 'digits.dart';

/// Date formatting helpers.
extension PersianTimeDatePickersDateTimeExtension on DateTime {
  /// Converts the DateTime to a Persian date string, such as `1378/05/19`, or
  /// `۱۳۷۸/۰۵/۱۹` with [persianDigits].
  String toPersianDate({bool persianDigits = false}) {
    final date = Jalali.fromDateTime(this);
    final text =
        '${date.year}/${'${date.month}'.addExtraZero}/${'${date.day}'.addExtraZero}';
    return persianDigits ? toPersianDigits(text) : text;
  }

  /// Converts the DateTime to a readable date string.
  ///
  /// In Jalali that is `شنبه، 16 بهمن 1400`, or `شنبه، ۱۶ بهمن ۱۴۰۰` with
  /// [persianDigits]. In Gregorian it is `Saturday, 5 February 2022`.
  String toFancyString({bool isJalali = true, bool persianDigits = false}) {
    final String text;
    if (isJalali) {
      final date = Jalali.fromDateTime(this).formatter;
      text = '${date.wN}، ${date.d} ${date.mN} ${date.yyyy}';
    } else {
      final date = Gregorian.fromDateTime(this).formatter;
      text = '${date.wN}, ${date.d} ${date.mN} ${date.yyyy}';
    }
    return persianDigits ? toPersianDigits(text) : text;
  }
}

/// Time formatting helpers.
extension PersianTimeDatePickersTimeOfDayExtension on TimeOfDay {
  /// Converts the TimeOfDay to an `HH:mm` string, such as `16:05`, or `۱۶:۰۵`
  /// with [persianDigits].
  String toFancyString({bool persianDigits = false}) {
    final text = '${'$hour'.addExtraZero}:${'$minute'.addExtraZero}';
    return persianDigits ? toPersianDigits(text) : text;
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
