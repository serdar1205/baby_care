import 'package:baby_care/features/subscriprion/data/subscription_payment_url_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionPaymentUrlParser', () {
    test('parses url at root', () {
      final uri = SubscriptionPaymentUrlParser.parse({
        'url': 'https://pay.example/checkout',
      });
      expect(uri?.toString(), 'https://pay.example/checkout');
    });

    test('parses url inside data map', () {
      final uri = SubscriptionPaymentUrlParser.parse({
        'data': {'payment_url': 'https://pay.example/p'},
      });
      expect(uri?.host, 'pay.example');
    });

    test('parses string data', () {
      final uri = SubscriptionPaymentUrlParser.parse({
        'data': 'https://pay.example/s',
      });
      expect(uri?.path, '/s');
    });

    test('returns null when missing', () {
      expect(SubscriptionPaymentUrlParser.parse({'data': {}}), isNull);
      expect(SubscriptionPaymentUrlParser.parse(null), isNull);
    });
  });
}
