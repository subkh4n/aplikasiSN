import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../data/models/program_schedule.dart';

class ScheduleMenuScreen extends StatefulWidget {
  final List<ProgramSchedule> schedules;

  const ScheduleMenuScreen({super.key, required this.schedules});

  @override
  State<ScheduleMenuScreen> createState() => _ScheduleMenuScreenState();
}

class _ScheduleMenuScreenState extends State<ScheduleMenuScreen> {
  String? _selectedHari;

  @override
  void initState() {
    super.initState();
    // Default to the current day in WIB if possible
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final List<String> days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Ahad',
    ];
    final currentDayStr = days[now.weekday - 1];

    if (widget.schedules.any(
      (s) => s.hari.toLowerCase() == currentDayStr.toLowerCase(),
    )) {
      _selectedHari = currentDayStr;
    } else if (widget.schedules.isNotEmpty) {
      _selectedHari = widget.schedules.first.hari;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.schedules.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada jadwal',
          style: TextStyle(color: AppColors.white70),
        ),
      );
    }

    final scheduleItems = _selectedHari != null
        ? widget.schedules
              .firstWhere(
                (s) => s.hari.toLowerCase() == _selectedHari!.toLowerCase(),
                orElse: () => widget.schedules.first,
              )
              .jadwal
        : widget.schedules.first.jadwal;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Text('Jadwal Program', style: AppTextStyles.programTitle),
          const SizedBox(height: 10),
          // ── Selector Hari yang Eye-Catching & Kompak ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.35),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.gold,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedHari,
                      isDense: true,
                      isExpanded: true,
                      dropdownColor: AppColors.surface,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.gold,
                        size: 22,
                      ),
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedHari = newValue;
                          });
                        }
                      },
                      items: widget.schedules.map<DropdownMenuItem<String>>((
                        ProgramSchedule schedule,
                      ) {
                        return DropdownMenuItem<String>(
                          value: schedule.hari,
                          child: Text(schedule.hari),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          // ── Daftar Program Acara yang Rapi & Eye-Catching ──
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(top: 2, bottom: 20),
              itemCount: scheduleItems.length,
              separatorBuilder: (context, index) => Divider(
                color: AppColors.white10.withValues(alpha: 0.6),
                height: 1,
              ),
              itemBuilder: (context, index) {
                final item = scheduleItems[index];
                final isLive = _isCurrentlyAiring(
                  _selectedHari ?? '',
                  item.jam,
                );

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? const Color(0xFF10B981).withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isLive
                        ? Border.all(
                            color: const Color(
                              0xFF10B981,
                            ).withValues(alpha: 0.4),
                            width: 0.8,
                          )
                        : null,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge Jam Acara
                      Container(
                        width: 96,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isLive
                              ? const Color(0xFF10B981).withValues(alpha: 0.15)
                              : AppColors.gold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isLive
                                ? const Color(0xFF10B981).withValues(alpha: 0.5)
                                : AppColors.gold.withValues(alpha: 0.25),
                            width: 0.8,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            item.jam,
                            style: TextStyle(
                              color: isLive
                                  ? const Color(0xFF10B981)
                                  : AppColors.goldLight,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Judul & Pemateri/Penyiar Acara
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.program,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (isLive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'LIVE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.bersama,
                              style: AppTextStyles.programSpeaker.copyWith(
                                fontSize: 12.5,
                                color: AppColors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Cek apakah program ini sedang tayang saat ini (WIB)
  bool _isCurrentlyAiring(String hari, String jam) {
    try {
      final now = DateTime.now().toUtc().add(const Duration(hours: 7));
      final List<String> days = [
        'Senin',
        'Selasa',
        'Rabu',
        'Kamis',
        'Jumat',
        'Sabtu',
        'Ahad',
      ];
      final todayStr = days[now.weekday - 1];
      if (todayStr.toLowerCase() != hari.toLowerCase()) return false;

      final parts = jam.split('-');
      if (parts.length != 2) return false;

      final startParts = parts[0].trim().replaceAll(':', '.').split('.');
      final endParts = parts[1].trim().replaceAll(':', '.').split('.');
      if (startParts.length < 2 || endParts.length < 2) return false;

      final startHour = int.parse(startParts[0]);
      final startMinute = int.parse(startParts[1]);
      final endHour = int.parse(endParts[0]);
      final endMinute = int.parse(endParts[1]);

      final currentMinutes = now.hour * 60 + now.minute;
      final startTotalMinutes = startHour * 60 + startMinute;
      var endTotalMinutes = endHour * 60 + endMinute;

      if (endTotalMinutes < startTotalMinutes) {
        endTotalMinutes += 24 * 60;
        if (currentMinutes < startTotalMinutes) {
          return (currentMinutes + 24 * 60) >= startTotalMinutes &&
              (currentMinutes + 24 * 60) < endTotalMinutes;
        }
      }

      return currentMinutes >= startTotalMinutes &&
          currentMinutes < endTotalMinutes;
    } catch (_) {
      return false;
    }
  }
}
