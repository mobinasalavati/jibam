import 'package:financial_management/features/security/data/pin_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PinStorage.hashPin', () {
    test('produces the same hash for the same PIN and salt', () {
      final a = PinStorage.hashPin('1234', 'salt-a');
      final b = PinStorage.hashPin('1234', 'salt-a');
      expect(a, b);
    });

    test(
      'produces a different hash for a different PIN with the same salt',
      () {
        final a = PinStorage.hashPin('1234', 'salt-a');
        final b = PinStorage.hashPin('4321', 'salt-a');
        expect(a, isNot(b));
      },
    );

    test(
      'produces a different hash for the same PIN with a different salt',
      () {
        final a = PinStorage.hashPin('1234', 'salt-a');
        final b = PinStorage.hashPin('1234', 'salt-b');
        expect(a, isNot(b));
      },
    );
  });
}
