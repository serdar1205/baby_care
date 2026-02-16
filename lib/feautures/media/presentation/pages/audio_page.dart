import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AudioPage extends StatelessWidget {
  const AudioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('audio bölümi'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Text('logo'),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: _AudioTile(title: 'sesli makala'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _AudioTile(title: 'çagalar üçin aýdymlar'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _AudioTile(title: 'hüwdüler'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioTile extends StatelessWidget {
  final String title;

  const _AudioTile({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
