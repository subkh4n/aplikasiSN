import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../data/services/audio_service.dart';

/// Volume control button with a popup vertical slider.
class VolumeButton extends StatefulWidget {
  const VolumeButton({super.key});

  @override
  State<VolumeButton> createState() => _VolumeButtonState();
}

class _VolumeButtonState extends State<VolumeButton> {
  double _volume = 1.0;
  bool _showSlider = false;

  IconData get _volumeIcon {
    if (_volume == 0) return Icons.volume_off_rounded;
    if (_volume < 0.5) return Icons.volume_down_rounded;
    return Icons.volume_up_rounded;
  }

  void _onVolumeChanged(double value) {
    setState(() => _volume = value);
    AudioPlayerService().player.setVolume(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Slider popup
        AnimatedOpacity(
          opacity: _showSlider ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: _showSlider ? 120 : 0,
            child: _showSlider
                ? Container(
                    width: 44,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: RotatedBox(
                      quarterTurns: 3,
                      child: SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          activeTrackColor: AppColors.gold,
                          inactiveTrackColor: AppColors.white10,
                          thumbColor: AppColors.goldLight,
                          overlayColor: AppColors.gold.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: _volume,
                          onChanged: _onVolumeChanged,
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),

        const SizedBox(height: 6),

        // Volume icon button
        GestureDetector(
          onTap: () => setState(() => _showSlider = !_showSlider),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface.withValues(alpha: 0.6),
              border: Border.all(
                color: AppColors.white10,
                width: 1,
              ),
            ),
            child: Icon(
              _volumeIcon,
              color: AppColors.gold,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }
}
