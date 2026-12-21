import 'package:country_picker/country_picker.dart';

class CountryCodeItem {
  final String name;
  final String countryCode;
  final String phoneCode;

  const CountryCodeItem({
    required this.name,
    required this.countryCode,
    required this.phoneCode,
  });

  String get flag {
    return countryCode.toUpperCase().replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) => String.fromCharCode(match.group(0)!.codeUnitAt(0) + 127397),
    );
  }
}

final countries =
    CountryService()
        .getAll()
        .where((country) => country.countryCode != 'IL')
        .toList()
      ..sort((a, b) {
        if (a.countryCode == 'SA') return -1;
        if (b.countryCode == 'SA') return 1;
        return a.name.compareTo(b.name);
      });

final countryItems = countries.map((country) {
  return CountryCodeItem(
    name: country.name,
    countryCode: country.countryCode,
    phoneCode: country.phoneCode,
  );
}).toList();
