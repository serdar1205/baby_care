import 'dart:math' as math;

import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/app_settings/data/models/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Full-screen, non-interactive holiday decoration drawn on top of the app.
///
/// Place it once above the navigator (e.g. in `MaterialApp.builder`) so every
/// screen gets it without layout changes. Renders nothing for
/// [SeasonalTheme.none].
///
/// Runs continuously by default; repaints are capped at ~30 fps and no frames
/// are produced while the app is in the background. While [isPaused] it
/// renders nothing and its ticker is stopped.
///
/// Pass [playDuration] to fade out and stop after that much visible play
/// time instead (paused time does not count).
class SeasonalEffects extends StatelessWidget {
  const SeasonalEffects({
    super.key,
    required this.theme,
    this.isPaused = false,
    this.playDuration,
  });

  final SeasonalTheme theme;
  final bool isPaused;
  final Duration? playDuration;

  @override
  Widget build(BuildContext context) {
    final config = switch (theme) {
      SeasonalTheme.none => null,
      SeasonalTheme.newYear => _EffectConfig.snow,
      SeasonalTheme.march8 => _EffectConfig.flowers,
    };
    if (config == null) return const SizedBox.shrink();

    return IgnorePointer(
      child: RepaintBoundary(
        // Keyed so switching themes rebuilds the particle set.
        child: _FallingParticles(
          key: ValueKey(theme),
          config: config,
          isPaused: isPaused,
          playSeconds: switch (playDuration) {
            null => null,
            final duration => duration.inMicroseconds / _microsPerSecond,
          },
        ),
      ),
    );
  }
}

const _microsPerSecond = Duration.microsecondsPerSecond;

/// Decorative motion does not need 60/120 fps; halving repaints roughly
/// halves the GPU cost of a full-screen layer.
const _minFrameIntervalSeconds = 1 / 30;
const _fadeOutSeconds = 3.0;

enum _ParticleShape { snowflake, flower }

class _EffectConfig {
  const _EffectConfig({
    required this.shape,
    required this.count,
    required this.minSize,
    required this.maxSize,
    required this.minSpeed,
    required this.maxSpeed,
    required this.opacity,
  });

  final _ParticleShape shape;
  final int count;
  final double minSize;
  final double maxSize;

  /// Screen heights per second.
  final double minSpeed;
  final double maxSpeed;
  final double opacity;

  static const snow = _EffectConfig(
    shape: _ParticleShape.snowflake,
    count: 40,
    minSize: 2,
    maxSize: 5,
    minSpeed: 0.05,
    maxSpeed: 0.12,
    opacity: 0.5,
  );

  static const flowers = _EffectConfig(
    shape: _ParticleShape.flower,
    count: 14,
    minSize: 6,
    maxSize: 11,
    minSpeed: 0.04,
    maxSpeed: 0.08,
    opacity: 0.75,
  );
}

class _Particle {
  _Particle(math.Random random, _EffectConfig config)
    : x = random.nextDouble(),
      phase = random.nextDouble(),
      size = _lerp(config.minSize, config.maxSize, random.nextDouble()),
      speed = _lerp(config.minSpeed, config.maxSpeed, random.nextDouble()),
      swayAmplitude = _lerp(8, 24, random.nextDouble()),
      swayFrequency = _lerp(0.4, 1.2, random.nextDouble()),
      spin = _lerp(-1, 1, random.nextDouble()),
      colorIndex = random.nextInt(AppColors.flowerPetals.length);

  /// Horizontal anchor as a fraction of width.
  final double x;

  /// Initial vertical offset as a fraction of the fall cycle.
  final double phase;
  final double size;
  final double speed;
  final double swayAmplitude;
  final double swayFrequency;

  /// Radians per second.
  final double spin;
  final int colorIndex;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _FallingParticles extends StatefulWidget {
  const _FallingParticles({
    super.key,
    required this.config,
    required this.isPaused,
    this.playSeconds,
  });

  final _EffectConfig config;
  final bool isPaused;
  final double? playSeconds;

  @override
  State<_FallingParticles> createState() => _FallingParticlesState();
}

class _FallingParticlesState extends State<_FallingParticles>
    with SingleTickerProviderStateMixin {
  // Fixed seed keeps the layout stable across rebuilds.
  static const _seed = 2026;

  late final List<_Particle> _particles;
  late final Ticker _ticker;
  final _playedSeconds = ValueNotifier<double>(0);

  /// Play time accumulated before the current ticker run (ticker elapsed
  /// restarts from zero after every pause).
  double _playedBeforeRun = 0;
  bool _isFinished = false;

  @override
  void initState() {
    super.initState();
    final random = math.Random(_seed);
    _particles = List.generate(
      widget.config.count,
      (_) => _Particle(random, widget.config),
    );
    _ticker = createTicker(_onTick);
    if (!widget.isPaused) _ticker.start();
  }

  @override
  void didUpdateWidget(_FallingParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isFinished || widget.isPaused == oldWidget.isPaused) return;
    if (widget.isPaused) {
      _playedBeforeRun = _playedSeconds.value;
      _ticker.stop();
    } else {
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final played = _playedBeforeRun + elapsed.inMicroseconds / _microsPerSecond;
    final limit = widget.playSeconds;
    if (limit != null && played >= limit) {
      _ticker.stop();
      setState(() => _isFinished = true);
      return;
    }
    if (played - _playedSeconds.value < _minFrameIntervalSeconds) return;
    _playedSeconds.value = played;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _playedSeconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished || widget.isPaused) return const SizedBox.shrink();
    return CustomPaint(
      size: Size.infinite,
      painter: _ParticlesPainter(
        particles: _particles,
        config: widget.config,
        time: _playedSeconds,
        playSeconds: widget.playSeconds,
      ),
    );
  }
}

class _ParticlesPainter extends CustomPainter {
  _ParticlesPainter({
    required this.particles,
    required this.config,
    required this.time,
    this.playSeconds,
  }) : super(repaint: time);

  final List<_Particle> particles;
  final _EffectConfig config;
  final ValueNotifier<double> time;
  final double? playSeconds;

  final Paint _paint = Paint()..isAntiAlias = true;

  static const _petalCount = 5;

  /// Particle alpha for the current frame, including the fade-out.
  double _alpha = 0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final limit = playSeconds;
    final fade = limit == null
        ? 1.0
        : ((limit - t) / _fadeOutSeconds).clamp(0.0, 1.0);
    _alpha = config.opacity * fade;
    if (_alpha <= 0) return;

    for (final p in particles) {
      // Particles start/end slightly off-screen so they don't pop in.
      final margin = p.size * 2;
      final cycle = (p.phase + t * p.speed) % 1;
      final dy = cycle * (size.height + margin * 2) - margin;
      final dx =
          p.x * size.width +
          math.sin(t * p.swayFrequency + p.phase * math.pi * 2) *
              p.swayAmplitude;
      final center = Offset(dx, dy);

      switch (config.shape) {
        case _ParticleShape.snowflake:
          _paintSnowflake(canvas, center, p);
        case _ParticleShape.flower:
          _paintFlower(canvas, center, p, t);
      }
    }
  }

  void _paintSnowflake(Canvas canvas, Offset center, _Particle p) {
    _paint.color = AppColors.snowflake.withValues(alpha: _alpha);
    canvas.drawCircle(center, p.size, _paint);
  }

  void _paintFlower(Canvas canvas, Offset center, _Particle p, double t) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(t * p.spin + p.phase * math.pi * 2);

    _paint.color = AppColors.flowerPetals[p.colorIndex].withValues(
      alpha: _alpha,
    );
    final petal = Rect.fromCenter(
      center: Offset(0, -p.size * 0.6),
      width: p.size * 0.8,
      height: p.size * 1.2,
    );
    for (var i = 0; i < _petalCount; i++) {
      canvas
        ..drawOval(petal, _paint)
        ..rotate(math.pi * 2 / _petalCount);
    }

    _paint.color = AppColors.flowerCenter.withValues(alpha: _alpha);
    canvas
      ..drawCircle(Offset.zero, p.size * 0.3, _paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_ParticlesPainter oldDelegate) =>
      oldDelegate.particles != particles ||
      oldDelegate.config != config ||
      oldDelegate.playSeconds != playSeconds;
}
