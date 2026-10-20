import 'dart:async';

import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:flutter/material.dart';

enum AppToastKind { neutral, success, error }

class AppToast {
  AppToast._();

  static const Duration _minVisibleDuration = Duration(seconds: 6);
  static const Duration _maxVisibleDuration = Duration(seconds: 14);
  static const int _charsPerExtraSecond = 35;
  static const int _baseVisibleSeconds = 5;

  static OverlayEntry? _entry;
  static Timer? _hideTimer;

  static void show(
    BuildContext context,
    String message, {
    AppToastKind kind = AppToastKind.neutral,
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final text = message.trim();
    if (overlay == null || text.isEmpty) return;

    _hideTimer?.cancel();
    _removeEntry();

    final entry = OverlayEntry(
      builder: (context) =>
          _AppToastView(message: text, kind: kind, onDismiss: _removeEntry),
    );
    _entry = entry;
    overlay.insert(entry);
    _hideTimer = Timer(_durationFor(text), _removeEntry);
  }

  static Duration _durationFor(String message) {
    final rawSeconds =
        _baseVisibleSeconds + (message.length / _charsPerExtraSecond).ceil();
    final seconds = rawSeconds.clamp(
      _minVisibleDuration.inSeconds,
      _maxVisibleDuration.inSeconds,
    );
    return Duration(seconds: seconds.toInt());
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

class _AppToastView extends StatefulWidget {
  const _AppToastView({
    required this.message,
    required this.kind,
    required this.onDismiss,
  });

  final String message;
  final AppToastKind kind;
  final VoidCallback onDismiss;

  @override
  State<_AppToastView> createState() => _AppToastViewState();
}

class _AppToastViewState extends State<_AppToastView>
    with SingleTickerProviderStateMixin {
  static const double _horizontalMargin = 16;
  static const double _topMargin = 12;
  static const double _borderRadius = 16;
  static const double _horizontalPadding = 14;
  static const double _verticalPadding = 14;
  static const double _maxHeightFactor = 0.42;
  static const double _shadowBlur = 18;
  static const double _iconSize = 22;
  static const Offset _shadowOffset = Offset(0, 8);
  static const Duration _animationDuration = Duration(milliseconds: 280);

  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(curve);
    _fade = curve;
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget? _leadingFor(AppToastKind kind) {
    return switch (kind) {
      AppToastKind.success => const Icon(
        Icons.check_circle_rounded,
        color: AppColors.success,
        size: _iconSize,
      ),
      AppToastKind.error => const Icon(
        Icons.error_outline_rounded,
        color: AppColors.error,
        size: _iconSize,
      ),
      AppToastKind.neutral => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final maxHeight = MediaQuery.sizeOf(context).height * _maxHeightFactor;

    return Positioned(
      top: topInset + _topMargin,
      left: _horizontalMargin,
      right: _horizontalMargin,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: widget.onDismiss,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _horizontalPadding,
                      vertical: _verticalPadding,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_leadingFor(widget.kind) case final leading?) ...[
                          leading,
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: Text(
                            widget.message,
                            textAlign: TextAlign.start,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
