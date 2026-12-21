// lib/models/guest_info.dart
class GuestInfo {
  final String name;
  final String phoneNumber;
  final String email;

  const GuestInfo({
    required this.name,
    required this.phoneNumber,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone_number': phoneNumber,
    'email': email,
  };

  factory GuestInfo.fromJson(Map<String, dynamic> json) => GuestInfo(
    name: json['name'] as String,
    phoneNumber: json['phone_number'] as String,
    email: json['email'] as String,
  );
}
