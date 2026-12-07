import 'package:baby_care/features/app_version/data/models/app_version_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppVersionInfo.fromJson', () {
    test('parses force update flags from data wrapper', () {
      final info = AppVersionInfo.fromJson({
        'success': true,
        'data': {
          'platform': 'android',
          'current_version': '1.0.0',
          'required_version': '1.2.0',
          'update_available': true,
          'force_update': true,
        },
      });

      expect(info.platform, 'android');
      expect(info.currentVersion, '1.0.0');
      expect(info.requiredVersion, '1.2.0');
      expect(info.updateAvailable, isTrue);
      expect(info.forceUpdate, isTrue);
    });

    test('treats numeric flags as booleans', () {
      final info = AppVersionInfo.fromJson({
        'data': {'update_available': 1, 'force_update': 0},
      });

      expect(info.updateAvailable, isTrue);
      expect(info.forceUpdate, isFalse);
    });
  });
}
