import 'package:baby_care/features/subscriprion/data/subscription_payment_url_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionPaymentUrlParser', () {
    test('parses session at root', () {
      final session = SubscriptionPaymentUrlParser.parseSession({
        'payment_id': 91,
        'url': 'https://pay.example/checkout',
      });
      expect(session?.paymentId, 91);
      expect(session?.checkoutUri.toString(), 'https://pay.example/checkout');
    });

    test('parses session inside data map', () {
      final session = SubscriptionPaymentUrlParser.parseSession({
        'data': {'payment_id': '33', 'payment_url': 'https://pay.example/p'},
      });
      expect(session?.paymentId, 33);
      expect(session?.checkoutUri.host, 'pay.example');
    });

    test('returns null when payment_id is missing', () {
      final session = SubscriptionPaymentUrlParser.parseSession({
        'data': {'payment_url': 'https://pay.example/s'},
      });
      expect(session, isNull);
    });

    test('returns null when missing', () {
      expect(SubscriptionPaymentUrlParser.parseSession({'data': {}}), isNull);
      expect(SubscriptionPaymentUrlParser.parseSession(null), isNull);
    });
  });
}
