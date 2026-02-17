import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';


class UserDetailsPage extends StatelessWidget {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Пользователь')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            children: const [
              _InfoRow('ФИО', 'Имя Фамилия'),
              _InfoRow('Телефон', '+993 6X XX XX XX'),
              _InfoRow('Email', 'email@example.com'),
              _InfoRow('Адрес', 'Адрес (если есть)'),
              _InfoRow('Возраст', '28'),
              _InfoRow('Дети', '2'),
              _InfoRow('Возраст младшего', '8 месяцев'),
              _InfoRow('Пол', 'Женский'),
              _InfoRow('Беременна', 'Нет'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                // TODO: change password page
              },
              child: const Text('Сменить пароль'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
