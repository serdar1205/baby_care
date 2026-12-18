import 'package:baby_care/core/constants/subscription_payment_constants.dart';

class UserModel {
  final int? id;
  final String? fullName;
  final String? phone;
  final String? email;
  final int? age;
  final String? gender;
  final String? location;
  final int? childrenCount;
  final String? youngestChildAgeMonths;
  final bool? isPregnant;
  final bool? status;
  final String? subscriptionStatus;
  final DateTime? subscriptionEndsAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// True when the user has an active subscription (from API subscription_status).
  bool get isSubscribed => subscriptionStatus?.toLowerCase() == 'active';

  /// Accounts that must never see subscription or payment UI.
  bool get isPaymentExempt =>
      SubscriptionPaymentConstants.paymentExemptUserIds.contains(id) ||
      SubscriptionPaymentConstants.isPaymentExemptPhone(phone);

  /// Whether gated content should be shown unlocked.
  bool get hasContentAccess => isPaymentExempt || isSubscribed;

  const UserModel({
    this.id,
    this.fullName,
    this.phone,
    this.email,
    this.age,
    this.gender,
    this.location,
    this.childrenCount,
    this.youngestChildAgeMonths,
    this.isPregnant,
    this.status,
    this.subscriptionStatus,
    this.subscriptionEndsAt,
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      age: json['age'] as int?,
      gender: json['gender'] as String?,
      location: json['location'] as String?,
      childrenCount: json['children_count'] as int?,
      youngestChildAgeMonths: json['youngest_child_age_months'] as String?,
      isPregnant: _parseBool(json['is_pregnant']), // ✅
      status: _parseBool(json['status']), // ✅
      subscriptionStatus: _parseStatus(json['subscription_status']),
      subscriptionEndsAt: _parseDate(json['subscription_ends_at']),
      createdAt: _parseDate(json['created_at']),
      updatedAt: _parseDate(json['updated_at']),
    );
  }

  static String? _parseStatus(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is! String || value.isEmpty) return null;
    final normalized = value.contains(' ') && !value.contains('T')
        ? value.replaceFirst(' ', 'T')
        : value;
    return DateTime.tryParse(normalized);
  }

  static bool? _parseBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is int) return value != 0;
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'age': age,
      'gender': gender,
      'location': location,
      'children_count': childrenCount,
      'youngest_child_age_months': youngestChildAgeMonths,
      'is_pregnant': isPregnant,
      'status': status,
      'subscription_status': subscriptionStatus,
      'subscription_ends_at': subscriptionEndsAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  /// Payload for PATCH /profile: only editable fields in snake_case.
  Map<String, dynamic> toPatchJson() {
    return {
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (age != null) 'age': age == 0 ? null : age,
      if (gender != null) 'gender': gender,
      if (location != null) 'location': location,
      if (childrenCount != null) 'children_count': childrenCount,
      if (youngestChildAgeMonths != null)
        'youngest_child_age_months': youngestChildAgeMonths,
      if (isPregnant != null) 'is_pregnant': isPregnant,
    };
  }

  UserModel copyWith({
    int? id,
    String? fullName,
    String? phone,
    String? email,
    int? age,
    String? gender,
    String? location,
    int? childrenCount,
    String? youngestChildAgeMonths,
    bool? isPregnant,
    bool? status,
    String? subscriptionStatus,
    DateTime? subscriptionEndsAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      location: location ?? this.location,
      childrenCount: childrenCount ?? this.childrenCount,
      youngestChildAgeMonths:
          youngestChildAgeMonths ?? this.youngestChildAgeMonths,
      isPregnant: isPregnant ?? this.isPregnant,
      status: status ?? this.status,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionEndsAt: subscriptionEndsAt ?? this.subscriptionEndsAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
