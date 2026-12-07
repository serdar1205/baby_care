import 'dart:async';

import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

class AppToast {
  AppToast._();

  static const Duration _visibleDuration = Duration(seconds: 7);
  static OverlayEntry? _entry;
  static Timer? _hideTimer;

  static void show(BuildContext context, String message) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _hideTimer?.cancel();
    _removeEntry();

    final entry = OverlayEntry(
      builder: (context) => _AppToastView(message: message),
    );
    _entry = entry;
    overlay.insert(entry);
    _hideTimer = Timer(_visibleDuration, _removeEntry);
  }

  static void _removeEntry() {
    _hideTimer?.cancel();
    _hideTimer = null;
    final entry = _entry;
    _entry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }
}

class _AppToastView extends StatelessWidget {
  const _AppToastView({required this.message});

  final String message;

  static const double _horizontalMargin = 24;
  static const double _bottomMargin = 24;
  static const double _borderRadius = 14;
  static const double _horizontalPadding = 16;
  static const double _verticalPadding = 14;
  static const double _shadowBlur = 16;
  static const Offset _shadowOffset = Offset(0, 6);

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Positioned(
      left: _horizontalMargin,
      right: _horizontalMargin,
      bottom: bottomInset + _bottomMargin,
      child: Material(
        color: Colors.transparent,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(_borderRadius),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.overlayLight,
                  blurRadius: _shadowBlur,
                  offset: _shadowOffset,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _horizontalPadding,
                vertical: _verticalPadding,
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
