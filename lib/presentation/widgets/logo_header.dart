import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Circular logo widget with an animated golden ring when streaming is active.
/// Uses the custom logo.png asset (not Flutter's default icon).
class LogoHeader extends StatefulWidget {
  final bool isPlaying;

  const LogoHeader({super.key, this.isPlaying = false});

  @override
  State<LogoHeader> createState() => _LogoHeaderState();
}

class _LogoHeaderState extends State<LogoHeader>
    with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Continuous rotation for the golden ring
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    // Pulse glow effect
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween<double>(begin: 0.15, end: 0.45).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isPlaying) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(LogoHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _startAnimations();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _stopAnimations();
    }
  }

  void _startAnimations() {
    _rotationController.repeat();
    _pulseController.repeat(reverse: true);
  }

  void _stopAnimations() {
    _rotationController.stop();
    _pulseController.stop();
    _pulseController.animateTo(0.0,
        duration: const Duration(milliseconds: 500));
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double logoSize = 200;
    const double ringSize = 224;

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ── Animated rotating golden ring ──
          if (widget.isPlaying)
            AnimatedBuilder(
              animation: Listenable.merge([_rotationController, _pulseAnimation]),
              builder: (context, child) {
                return Transform.rotate(
                  angle: _rotationController.value * 2 * math.pi,
                  child: Container(
                    width: ringSize,
                    height: ringSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [
                          AppColors.gold.withValues(alpha: 0.0),
                          AppColors.goldLight.withValues(alpha: 0.8),
                          AppColors.gold,
                          AppColors.goldDark.withValues(alpha: 0.8),
                          AppColors.gold.withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold
                              .withValues(alpha: _pulseAnimation.value),
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

          // ── Static ring border when not playing ──
          if (!widget.isPlaying)
            Container(
              width: ringSize,
              height: ringSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white10,
                  width: 2,
                ),
              ),
            ),

          // ── Inner dark circle + logo.png ──
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Container(
                width: logoSize,
                height: logoSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.backgroundDark,
                  border: Border.all(
                    color: widget.isPlaying
                        ? AppColors.gold.withValues(alpha: 0.5)
                        : AppColors.white10,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isPlaying
                          ? AppColors.gold
                              .withValues(alpha: _pulseAnimation.value * 0.5)
                          : AppColors.gold.withValues(alpha: 0.15),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
