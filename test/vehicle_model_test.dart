import 'package:customerapp/models/bookings/vehicle_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the vehicle\'s own capacity', () {
    final v = Vehicle.fromJson({
      'id': '1',
      'make': 'Mercedes',
      'model': 'Sprinter (14 Seater)',
      'passenger_capacity': 14,
      'luggage_capacity': 14,
    });
    expect(v.passengerCapacity, 14);
    expect(v.luggageCapacity, 14);
  });

  test('capacity is null when the API does not send it', () {
    final v = Vehicle.fromJson({'id': '1', 'passenger_capacity': null});
    expect(v.passengerCapacity, isNull);
    expect(v.luggageCapacity, isNull);
  });
}
