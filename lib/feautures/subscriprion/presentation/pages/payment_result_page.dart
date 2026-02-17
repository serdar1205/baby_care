import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class PaymentsHistoryPage extends StatelessWidget {
  const PaymentsHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = const [
      _PaymentItem(date: '2026-02-10', amount: '10 TMT', status: 'Успешно'),
      _PaymentItem(date: '2026-01-10', amount: '10 TMT', status: 'Успешно'),
      _PaymentItem(date: '2025-12-10', amount: '10 TMT', status: 'Успешно'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('История оплат')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final p = items[index];

          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.date, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(p.status, style: const TextStyle(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Text(p.amount, style: const TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaymentItem {
  final String date;
  final String amount;
  final String status;

  const _PaymentItem({
    required this.date,
    required this.amount,
    required this.status,
  });
}
