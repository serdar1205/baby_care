class VerifyOtpResult {
  const VerifyOtpResult({required this.isNew});

  final bool isNew;

  factory VerifyOtpResult.fromResponse(dynamic json) {
    if (json is! Map) return const VerifyOtpResult(isNew: false);
    final data = json['data'];
    final source = data is Map ? data : json;
    return VerifyOtpResult(isNew: parseIsNew(source['is_new']));
  }
}

bool parseIsNew(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.toLowerCase();
    return lower == 'true' || lower == '1';
  }
  return false;
}

class OtpRequestResult {
  const OtpRequestResult({
    required this.success,
    required this.message,
    required this.delivery,
    this.deliveryMessage,
  });

  final bool success;
  final String message;
  final String delivery;
  final String? deliveryMessage;

  bool get isManual => delivery == 'manual';

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) {
    return OtpRequestResult(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      delivery: json['delivery']?.toString() ?? 'sms',
      deliveryMessage: json['delivery_message']?.toString(),
    );
  }
}
