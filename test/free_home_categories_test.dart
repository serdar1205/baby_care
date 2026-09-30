import 'package:baby_care/features/home/presentation/free_home_categories.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('first four home categories are free', () {
    expect(isFreeHomeCategory(0), isTrue);
    expect(isFreeHomeCategory(3), isTrue);
    expect(isFreeHomeCategory(4), isFalse);
    expect(isFreeHomeCategory(-1), isFalse);
  });
}
