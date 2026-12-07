import 'package:baby_care/features/subscriprion/domain/subscription_plan.dart';

final class PlanDto {
  const PlanDto({
    required this.id,
    required this.nameTm,
    required this.nameRu,
    required this.days,
    required this.price,
    required this.currency,
    required this.isActive,
    required this.sortOrder,
  });

  factory PlanDto.fromJson(Map<String, dynamic> json) {
    return PlanDto(
      id: _toInt(json['id']),
      nameTm: (json['name_tm'] as String?)?.trim() ?? '',
      nameRu: (json['name_ru'] as String?)?.trim() ?? '',
      days: _toInt(json['days']),
      price: _toDouble(json['price']),
      currency: (json['currency'] as String?)?.trim() ?? '',
      isActive: json['is_active'] == true,
      sortOrder: _toInt(json['sort_order']),
    );
  }

  final int id;
  final String nameTm;
  final String nameRu;
  final int days;
  final double price;
  final String currency;
  final bool isActive;
  final int sortOrder;

  SubscriptionPlan toDomain() {
    return SubscriptionPlan(
      id: id,
      nameTm: nameTm,
      nameRu: nameRu,
      days: days,
      price: price,
      currency: currency,
      isActive: isActive,
      sortOrder: sortOrder,
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
