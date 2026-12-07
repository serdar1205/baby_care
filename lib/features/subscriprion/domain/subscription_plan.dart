final class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.nameTm,
    required this.nameRu,
    required this.days,
    required this.price,
    required this.currency,
    required this.isActive,
    required this.sortOrder,
  });

  final int id;
  final String nameTm;
  final String nameRu;
  final int days;
  final double price;
  final String currency;
  final bool isActive;
  final int sortOrder;
}
