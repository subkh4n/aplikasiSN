import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../data/models/program_schedule.dart';

class ScheduleMenuScreen extends StatefulWidget {
  final List<ProgramSchedule> schedules;
  final ProgramItem? currentProgram;

  const ScheduleMenuScreen({
    super.key,
    required this.schedules,
    this.currentProgram,
  });

  @override
  State<ScheduleMenuScreen> createState() => _ScheduleMenuScreenState();
}

class _ScheduleMenuScreenState extends State<ScheduleMenuScreen> {
  String? _selectedHari;
  Timer? _refreshTimer;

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

    // Auto-refresh LIVE status setiap 30 detik agar perpindahan jam otomatis terupdate
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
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

    final activeIndex = _getActiveLiveIndex(scheduleItems);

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
                final isLive = (activeIndex == index);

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
                                      horizontal: 7,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981),
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF10B981).withValues(alpha: 0.4),
                                          blurRadius: 6,
                                          spreadRadius: 1,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'LIVE',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                      ],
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

  /// Cek apakah hari yang dipilih adalah hari ini (WIB)
  bool _isToday(String hari) {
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
    return todayStr.toLowerCase() == hari.toLowerCase();
  }

  String _cleanTimeStr(String time) {
    final lower = time.toLowerCase().trim();
    if (lower == 'dzuhur' || lower == 'dhuhur') return '11.45';
    if (lower == 'magrib' || lower == 'maghrib') return '18.00';
    if (lower == "isya'" || lower == 'isya') return '19.00';
    if (lower == 'subuh' || lower == 'shubuh') return '04.10';
    if (lower == 'ashar' || lower == 'ashr') return '15.00';
    return time;
  }

  int? _parseToMinutes(String timeStr) {
    final cleaned = _cleanTimeStr(timeStr.trim());
    final parts = cleaned.replaceAll(':', '.').split('.');
    if (parts.isEmpty) return null;
    final h = int.tryParse(parts[0].trim());
    if (h == null) return null;
    final m = parts.length > 1 ? (int.tryParse(parts[1].trim()) ?? 0) : 0;
    return h * 60 + m;
  }

  /// Cek apakah jam program sedang berlangsung saat ini (WIB)
  bool _isCurrentlyAiring(String jam) {
    try {
      final now = DateTime.now().toUtc().add(const Duration(hours: 7));
      final currentMinutes = now.hour * 60 + now.minute;

      final parts = jam.split('-');
      if (parts.length != 2) return false;

      final startMinutes = _parseToMinutes(parts[0]);
      final endMinutes = _parseToMinutes(parts[1]);

      if (startMinutes == null || endMinutes == null) return false;

      if (endMinutes < startMinutes) {
        // Melewati tengah malam
        return currentMinutes >= startMinutes || currentMinutes < endMinutes;
      }

      return currentMinutes >= startMinutes && currentMinutes < endMinutes;
    } catch (_) {
      return false;
    }
  }

  /// Menentukan index item yang sedang berstatus LIVE
  int? _getActiveLiveIndex(List<ProgramItem> items) {
    if (!_isToday(_selectedHari ?? '')) return null;

    // 1. Cek kecocokan langsung dengan currentProgram jika ada
    if (widget.currentProgram != null) {
      final idx = items.indexWhere(
        (it) =>
            it.program == widget.currentProgram!.program &&
            it.jam == widget.currentProgram!.jam,
      );
      if (idx != -1) return idx;
    }

    // 2. Evaluasi jam secara mandiri jika currentProgram belum terisi
    for (int i = 0; i < items.length; i++) {
      if (_isCurrentlyAiring(items[i].jam)) {
        return i;
      }
    }
    return null;
  }
}
