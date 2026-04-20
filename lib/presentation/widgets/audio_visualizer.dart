import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Golden audio visualizer bars that animate when playing.
class AudioVisualizer extends StatefulWidget {
  final bool isActive;

  const AudioVisualizer({super.key, required this.isActive});

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  static const int _barCount = 24;
  static const double _barWidth = 4.0;
  static const double _barSpacing = 2.0;
  static const double _maxHeight = 36.0;

  @override
  void initState() {
    super.initState();

    _controllers = List.generate(_barCount, (index) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 300 + (index * 73 % 500)),
      );
    });

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0.12, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    if (widget.isActive) {
      _startAnimations();
    }
  }

  @override
  void didUpdateWidget(AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _startAnimations();
    } else if (!widget.isActive && oldWidget.isActive) {
      _stopAnimations();
    }
  }

  void _startAnimations() {
    for (final controller in _controllers) {
      controller.repeat(reverse: true);
    }
  }

  void _stopAnimations() {
    for (final controller in _controllers) {
      controller.animateTo(0.12, duration: const Duration(milliseconds: 400));
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: _maxHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_barCount, (index) {
          return AnimatedBuilder(
            animation: _animations[index],
            builder: (context, child) {
              final value = _animations[index].value;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: _barSpacing / 2),
                width: _barWidth,
                height: _maxHeight * value,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_barWidth / 2),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      AppColors.goldDark,
                      AppColors.gold.withValues(alpha: 0.6 + (0.4 * value)),
                      AppColors.goldLight.withValues(alpha: 0.5 + (0.5 * value)),
                    ],
                  ),
                ),
              );
            },
          );
        }),
      ),
    );
  }
}
