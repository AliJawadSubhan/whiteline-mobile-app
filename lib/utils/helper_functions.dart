class HelperFunctions {
  static String formatPhoneNumber(String phoneNumber) {
    // Remove all non-digit characters except '+'
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // If it starts with +966, format it
    if (cleaned.startsWith('+966')) {
      // Get the digits after +966
      String digits = cleaned.substring(4); // Remove +966
      digits = digits.replaceAll(RegExp(r'\D'), ''); // Keep only digits

      // Limit to 9 digits
      if (digits.length > 9) {
        digits = digits.substring(0, 9);
      }

      // Format as +966-XX-XXX-XXX
      String formatted = '+966-';
      for (int i = 0; i < digits.length; i++) {
        if (i == 2 || i == 5) {
          formatted += '-';
        }
        formatted += digits[i];
      }

      return formatted;
    }

    // If no country code, just return as is
    return phoneNumber;
  }
}
