/// Returns [text] with Persian digits when [persian] is true.
String formatDigits(String text, {required bool persian}) => persian
    ? text.replaceAllMapped(
        RegExp('[0-9]'),
        (match) => String.fromCharCode(match[0]!.codeUnitAt(0) - 0x30 + 0x06f0),
      )
    : text;

/// The value of a typed Latin, Persian or Arabic digit, or null.
int? digitValue(String? character) {
  if (character == null || character.length != 1) return null;

  final code = character.codeUnitAt(0);
  for (final zero in const [0x30, 0x06f0, 0x0660]) {
    if (code >= zero && code <= zero + 9) return code - zero;
  }
  return null;
}
