import 'package:baby_care/core/constants/payment_availability.dart';
import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel content access', () {
    test('active subscription grants access', () {
      final user = UserModel.fromJson(const {
        'id': 1,
        'subscription_status': 'active',
      });
      expect(user.isSubscribed, isTrue);
      expect(user.hasContentAccess, isTrue);
    });

    test('no subscription means no access, for every account', () {
      // The former App Store review exemptions must not unlock anything.
      for (final json in const [
        {'id': 8018},
        {'id': 42, 'phone': '+99361138385'},
        {'id': 8019},
      ]) {
        final user = UserModel.fromJson(json);
        expect(user.hasContentAccess, isFalse, reason: '$json');
      }
    });

    test('missing data has no access', () {
      const user = UserModel();
      expect(user.hasContentAccess, isFalse);
    });
  });

  group('PaymentAvailability', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('purchase UI is hidden on iOS', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(PaymentAvailability.isPurchaseUiAllowed, isFalse);
    });

    test('purchase UI is shown on Android', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(PaymentAvailability.isPurchaseUiAllowed, isTrue);
    });
  });
}
