import 'package:baby_care/features/auth/application/registration_profile.dart';
import 'package:baby_care/features/auth/data/models/otp_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VerifyOtpResult.fromResponse', () {
    test('reads is_new from data wrapper', () {
      expect(
        VerifyOtpResult.fromResponse({
          'success': true,
          'data': {'token': 'jwt', 'is_new': true},
        }).isNew,
        isTrue,
      );
      expect(
        VerifyOtpResult.fromResponse({
          'data': {'token': 'jwt', 'is_new': false},
        }).isNew,
        isFalse,
      );
    });

    test('treats missing is_new as existing user', () {
      expect(
        VerifyOtpResult.fromResponse({
          'data': {'token': 'jwt'},
        }).isNew,
        isFalse,
      );
    });
  });

  test('parseIsNew accepts bool, int, and string', () {
    expect(parseIsNew(true), isTrue);
    expect(parseIsNew(1), isTrue);
    expect(parseIsNew('1'), isTrue);
    expect(parseIsNew(0), isFalse);
    expect(parseIsNew(null), isFalse);
  });

  test('registrationUserFromForm maps profile fields and skips phone', () {
    final user = registrationUserFromForm(
      fullName: '  Ayna  ',
      ageText: '28',
      location: 'Ashgabat',
      gender: 'female',
      childrenCount: 2,
      youngestChildAgeMonths: '14',
      isPregnant: true,
    );

    expect(user.fullName, 'Ayna');
    expect(user.phone, isNull);
    expect(user.age, 28);
    expect(user.location, 'Ashgabat');
    expect(user.gender, 'female');
    expect(user.childrenCount, 2);
    expect(user.youngestChildAgeMonths, '14');
    expect(user.isPregnant, isTrue);
  });

  test('registrationUserFromForm ignores pregnancy unless female', () {
    final user = registrationUserFromForm(
      fullName: 'Mekan',
      gender: 'male',
      isPregnant: true,
      childrenCount: 0,
      youngestChildAgeMonths: '8',
    );

    expect(user.isPregnant, isNull);
    expect(user.youngestChildAgeMonths, isNull);
  });
}
