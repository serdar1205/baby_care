import 'package:baby_care/features/subscriprion/domain/subscription_checkout_session.dart';

/// Extracts checkout session payload from typical Laravel-style JSON responses.
class SubscriptionPaymentUrlParser {
  const SubscriptionPaymentUrlParser._();

  static SubscriptionCheckoutSession? parseSession(dynamic root) {
    final raw = _extractStringUrl(root);
    if (raw == null || raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    final paymentId = _extractPaymentId(root);
    if (paymentId == null) return null;
    return SubscriptionCheckoutSession(checkoutUri: uri, paymentId: paymentId);
  }

  static String? _extractStringUrl(dynamic root) {
    if (root == null) return null;
    if (root is String) return root;
    if (root is! Map) return null;
    final map = Map<String, dynamic>.from(root);

    const keys = ['url', 'webview_url', 'payment_url', 'checkout_url', 'link'];

    for (final key in keys) {
      final v = map[key];
      if (v is String && v.isNotEmpty) return v;
    }

    final data = map['data'];
    if (data is String && data.isNotEmpty) return data;
    if (data is Map) {
      final dataMap = Map<String, dynamic>.from(data);
      for (final key in keys) {
        final v = dataMap[key];
        if (v is String && v.isNotEmpty) return v;
      }
    }

    return null;
  }

  static int? _extractPaymentId(dynamic root) {
    if (root is! Map) return null;
    final map = Map<String, dynamic>.from(root);
    final direct = _asInt(map['payment_id']);
    if (direct != null) return direct;

    final data = map['data'];
    if (data is Map) {
      final dataMap = Map<String, dynamic>.from(data);
      final nested = _asInt(dataMap['payment_id']);
      if (nested != null) return nested;
    }
    return null;
  }

  static int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
