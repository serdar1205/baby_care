import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel payment exemption', () {
    test('user 8018 is payment exempt and has content access', () {
      final user = UserModel.fromJson(const {'id': 8018});
      expect(user.isPaymentExempt, isTrue);
      expect(user.hasContentAccess, isTrue);
      expect(user.isSubscribed, isFalse);
    });

    test('other users without subscription have no access', () {
      final user = UserModel.fromJson(const {'id': 8019});
      expect(user.isPaymentExempt, isFalse);
      expect(user.hasContentAccess, isFalse);
    });

    test('active subscription grants access', () {
      final user = UserModel.fromJson(const {
        'id': 1,
        'subscription_status': 'active',
      });
      expect(user.isPaymentExempt, isFalse);
      expect(user.hasContentAccess, isTrue);
    });

    test('missing id is not exempt', () {
      const user = UserModel();
      expect(user.isPaymentExempt, isFalse);
    });
  });
}
