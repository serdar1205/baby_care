/// Extracts a checkout [Uri] from typical Laravel-style JSON responses.
class SubscriptionPaymentUrlParser {
  const SubscriptionPaymentUrlParser._();

  static Uri? parse(dynamic root) {
    final raw = _extractStringUrl(root);
    if (raw == null || raw.isEmpty) return null;
    return Uri.tryParse(raw);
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
}
