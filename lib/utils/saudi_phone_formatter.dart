import 'package:customerapp/models/country_code_item.dart';
import 'package:flutter/services.dart';

// class SaudiPhoneFormatter extends TextInputFormatter {
//   @override
//   TextEditingValue formatEditUpdate(
//     TextEditingValue oldValue,
//     TextEditingValue newValue,
//   ) {
//     // Keep only digits and limit to 9
//     String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
//     if (digits.length > 9) {
//       digits = digits.substring(0, 9);
//     }
//
//     String formatted = '';
//
//     for (int i = 0; i < digits.length; i++) {
//       if (i == 2 || i == 5) {
//         formatted += '-';
//       }
//       formatted += digits[i];
//     }
//
//     return TextEditingValue(
//       text: formatted,
//       selection: TextSelection.collapsed(offset: formatted.length),
//     );
//   }
// }

class PhoneNumberFormatter extends TextInputFormatter {
  final int maxLength;
  final List<int> groupPositions; // positions *after* which to insert a dash

  PhoneNumberFormatter({
    required this.maxLength,
    this.groupPositions = const [],
  });

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');

    if (digits.length > maxLength) {
      digits = digits.substring(0, maxLength);
    }

    // If no grouping (generic countries), just return digits
    if (groupPositions.isEmpty) {
      return TextEditingValue(
        text: digits,
        selection: TextSelection.collapsed(offset: digits.length),
      );
    }

    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && groupPositions.contains(i)) {
        buffer.write('-');
      }
      buffer.write(digits[i]);
    }
    final formatted = buffer.toString();

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class PhoneRules {
  final int maxLength;
  final int minLength;
  final List<int> groupPositions;

  const PhoneRules({
    required this.maxLength,
    required this.minLength,
    this.groupPositions = const [],
  });

  static PhoneRules rulesForCountry(CountryCodeItem country) {
    // Saudi: 9 digits, grouped as XX-XXX-XXXX
    if (country.countryCode == 'SA') {
      return const PhoneRules(
        maxLength: 9,
        minLength: 9,
        groupPositions: [2, 5],
      );
    }

    // Generic fallback for every other country
    return const PhoneRules(
      maxLength: 10,
      minLength: 8,
      groupPositions: [], // no forced dashes
    );
  }
}
