import 'package:flutter/material.dart';

import '../../core/constants.dart';

/// Gold-styled Play / Stop button — enlarged, standalone (no skip controls).
class PlayPauseButton extends StatefulWidget {
  final PlaybackStatus status;
  final VoidCallback onPressed;

  const PlayPauseButton({
    super.key,
    required this.status,
    required this.onPressed,
  });

  @override
  State<PlayPauseButton> createState() => _PlayPauseButtonState();
}

class _PlayPauseButtonState extends State<PlayPauseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails _) => _scaleController.forward();
  void _handleTapUp(TapUpDetails _) => _scaleController.reverse();
  void _handleTapCancel() => _scaleController.reverse();

  @override
  Widget build(BuildContext context) {
    final isLoading = widget.status == PlaybackStatus.loading;
    final isPlaying = widget.status == PlaybackStatus.playing;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.goldLight,
                AppColors.gold,
                AppColors.goldDark,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.5),
                blurRadius: 20,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: isLoading
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.backgroundDark,
                      ),
                    )
                  : Icon(
                      isPlaying
                          ? Icons.stop_rounded
                          : Icons.play_arrow_rounded,
                      key: ValueKey(isPlaying ? 'stop' : 'play'),
                      size: 44,
                      color: AppColors.backgroundDark,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Possible playback statuses for the button.
enum PlaybackStatus { initial, loading, playing, paused, error }
