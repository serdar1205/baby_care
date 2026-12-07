import 'package:baby_care/features/auth/data/models/register_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RegisterRequest', () {
    test('toJson includes only full_name, phone, and password', () {
      final request = RegisterRequest(
        fullName: 'Jane Doe',
        phone: '993123456789',
        password: 'secret12',
      );

      expect(request.toJson(), {
        'full_name': 'Jane Doe',
        'phone': '+993123456789',
        'password': 'secret12',
      });
    });
  });
}
