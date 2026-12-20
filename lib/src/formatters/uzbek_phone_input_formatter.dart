import 'package:flutter/services.dart';

class UzbekPhoneInputFormatter extends TextInputFormatter {
  UzbekPhoneInputFormatter({this.countryCode = '998'});

  final String countryCode;

  static const _maxNationalDigits = 9;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = _digitsOnly(newValue.text);
    if (digits.isEmpty) digits = countryCode;
    if (!digits.startsWith(countryCode)) {
      digits = countryCode + digits;
    }

    final maxTotal = countryCode.length + _maxNationalDigits;
    if (digits.length > maxTotal) digits = digits.substring(0, maxTotal);

    final formatted = _format(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _format(String digits) {
    final national = digits.length > countryCode.length
        ? digits.substring(countryCode.length)
        : '';

    final buffer = StringBuffer('+$countryCode ');

    if (national.isEmpty) return buffer.toString();

    final p1 = national.substring(0, national.length.clamp(0, 2));
    buffer.write(p1);
    if (national.length <= 2) return buffer.toString();

    buffer.write(' ');
    final p2 = national.substring(2, national.length.clamp(2, 5));
    buffer.write(p2);
    if (national.length <= 5) return buffer.toString();

    buffer.write(' ');
    final p3 = national.substring(5, national.length.clamp(5, 7));
    buffer.write(p3);
    if (national.length <= 7) return buffer.toString();

    buffer.write(' ');
    final p4 = national.substring(7, national.length.clamp(7, 9));
    buffer.write(p4);
    return buffer.toString();
  }

  String _digitsOnly(String input) {
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final code = char.codeUnitAt(0);
      if (code >= 48 && code <= 57) buffer.write(char);
    }
    return buffer.toString();
  }
}
