import 'package:baby_care/features/subscriprion/data/subscription_payment_api.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildInitiateCardPaymentPayload', () {
    test('includes plan_id and rysgal gateway', () {
      final payload = buildInitiateCardPaymentPayload(
        planId: 12,
        gateway: SubscriptionPaymentGateway.rysgal,
      );

      expect(payload['plan_id'], 12);
      expect(payload['gateway'], 'rysgal');
    });

    test('includes senagat gateway value', () {
      final payload = buildInitiateCardPaymentPayload(
        planId: 40,
        gateway: SubscriptionPaymentGateway.senagat,
      );

      expect(payload['plan_id'], 40);
      expect(payload['gateway'], 'senagat');
    });

    test('includes mpi gateway value for Halk bank', () {
      final payload = buildInitiateCardPaymentPayload(
        planId: 5,
        gateway: SubscriptionPaymentGateway.halk,
      );

      expect(payload['plan_id'], 5);
      expect(payload['gateway'], 'mpi');
    });
  });

  group('SubscriptionPaymentStatusX', () {
    test('maps api string values', () {
      expect(
        SubscriptionPaymentStatusX.fromApiValue('success'),
        SubscriptionPaymentStatus.success,
      );
      expect(
        SubscriptionPaymentStatusX.fromApiValue('pending'),
        SubscriptionPaymentStatus.pending,
      );
      expect(
        SubscriptionPaymentStatusX.fromApiValue('failed'),
        SubscriptionPaymentStatus.failed,
      );
      expect(SubscriptionPaymentStatusX.fromApiValue('unknown'), isNull);
    });
  });

  group('parsePaymentStatusBody', () {
    test('reads status and admin message from the root object', () {
      final parsed = parsePaymentStatusBody({
        'status': 'success',
        'message': 'Salam! Tölegiňiz kabul edildi',
      });

      expect(parsed?.status, SubscriptionPaymentStatus.success);
      expect(parsed?.message, 'Salam! Tölegiňiz kabul edildi');
    });

    test('reads status and message nested under data', () {
      final parsed = parsePaymentStatusBody({
        'success': true,
        'data': {'status': 'success', 'message': 'Admin text'},
      });

      expect(parsed?.status, SubscriptionPaymentStatus.success);
      expect(parsed?.message, 'Admin text');
    });

    test('drops a blank message', () {
      final parsed = parsePaymentStatusBody({
        'status': 'pending',
        'message': '   ',
      });

      expect(parsed?.status, SubscriptionPaymentStatus.pending);
      expect(parsed?.message, isNull);
    });

    test('returns null when status is missing', () {
      expect(parsePaymentStatusBody({'message': 'only text'}), isNull);
    });
  });

  group('readApiSuccessMessage', () {
    test('prefers the root message used by promo redeem', () {
      expect(
        readApiSuccessMessage({
          'success': true,
          'message': 'Promokod kabul edildi',
          'data': {'message': 'nested'},
        }),
        'Promokod kabul edildi',
      );
    });
  });
}
