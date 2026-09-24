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
