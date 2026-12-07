import 'package:baby_care/core/network/auth_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthTokens.tryParse', () {
    test('parses login/register payload', () {
      final tokens = AuthTokens.tryParse({
        'success': true,
        'data': {
          'token': 'access-jwt',
          'refresh_token': 'refresh-jwt',
          'expires_in': 120,
          'refresh_expires_in': 240,
        },
      });

      expect(tokens, isNotNull);
      expect(tokens!.accessToken, 'access-jwt');
      expect(tokens.refreshToken, 'refresh-jwt');
    });

    test('parses production refresh payload', () {
      final tokens = AuthTokens.tryParse({
        'success': true,
        'data': {
          'user': {'id': 74, 'full_name': 'Mekan Agamyardow'},
          'token': 'access-jwt-from-refresh',
          'token_type': 'bearer',
          'expires_in': 120,
          'refresh_token': 'rotated-refresh-jwt',
          'refresh_expires_in': 240,
        },
      });

      expect(tokens, isNotNull);
      expect(tokens!.accessToken, 'access-jwt-from-refresh');
      expect(tokens.refreshToken, 'rotated-refresh-jwt');
    });

    test('returns empty refresh token when it is missing', () {
      final tokens = AuthTokens.tryParse({
        'data': {'token': 'access-jwt'},
      });

      expect(tokens?.accessToken, 'access-jwt');
      expect(tokens?.refreshToken, '');
    });

    test('returns null when access token is missing', () {
      expect(
        AuthTokens.tryParse({
          'data': {'refresh_token': 'refresh-jwt'},
        }),
        isNull,
      );
      expect(AuthTokens.tryParse(null), isNull);
      expect(AuthTokens.tryParse({'data': {}}), isNull);
    });
  });
}
