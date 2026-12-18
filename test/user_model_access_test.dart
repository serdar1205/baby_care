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

    test('phone 61138385 is exempt in any format', () {
      for (final phone in ['61138385', '+99361138385', '+993 61 13 83 85']) {
        final user = UserModel.fromJson({'id': 42, 'phone': phone});
        expect(user.isPaymentExempt, isTrue, reason: phone);
        expect(user.hasContentAccess, isTrue, reason: phone);
      }
    });

    test('other phones are not exempt', () {
      final user = UserModel.fromJson(const {
        'id': 42,
        'phone': '+99361138386',
      });
      expect(user.isPaymentExempt, isFalse);
    });

    test('missing id is not exempt', () {
      const user = UserModel();
      expect(user.isPaymentExempt, isFalse);
    });
  });
}
