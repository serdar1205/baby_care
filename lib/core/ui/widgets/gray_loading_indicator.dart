import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';


/// Серый индикатор загрузки для использования по всему приложению
class GrayLoadingIndicator extends StatelessWidget {
  final double? size;
  final double strokeWidth;

  const GrayLoadingIndicator({
    super.key,
    this.size,
    this.strokeWidth = 2,
  });

  @override
  Widget build(BuildContext context) {
    final indicator = CircularProgressIndicator(
      color: AppColors.textSecondary,
      strokeWidth: strokeWidth,
    );

    if (size != null) {
      return SizedBox(
        width: size,
        height: size,
        child: indicator,
      );
    }

    return indicator;
  }
}









