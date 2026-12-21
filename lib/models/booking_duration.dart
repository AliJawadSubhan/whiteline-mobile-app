class BookingDuration {
  final int hours;
  final int includedKm;

  BookingDuration({required this.hours, required this.includedKm});

  String get label => '$hours hours ($includedKm km included)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BookingDuration &&
        other.hours == hours &&
        other.includedKm == includedKm;
  }

  @override
  int get hashCode => hours.hashCode ^ includedKm.hashCode;
}
