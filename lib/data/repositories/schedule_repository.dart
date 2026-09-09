import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/program_schedule.dart';

class ScheduleRepository {
  List<ProgramSchedule> _schedules = [];

  Future<void> loadSchedules() async {
    try {
      final String response = await rootBundle.loadString('assets/program.json');
      final data = await json.decode(response);
      final List<dynamic> list = data['jadwal_radio_suara_nabawiy'];
      _schedules = list.map((e) => ProgramSchedule.fromJson(e)).toList();
    } catch (e) {
      // Handle error gracefully
      _schedules = [];
    }
  }

  List<ProgramSchedule> get schedules => _schedules;

  /// Returns the current program based on WIB (UTC+7) time.
  ProgramItem? getCurrentProgram() {
    if (_schedules.isEmpty) return null;

    // Convert current time to WIB (UTC+7)
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final dayIndex = now.weekday; // 1 = Monday, 7 = Sunday
    
    final List<String> days = [
      'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Ahad'
    ];
    final currentDayStr = days[dayIndex - 1];

    final todaySchedule = _schedules.firstWhere(
      (s) => s.hari.toLowerCase() == currentDayStr.toLowerCase(),
      orElse: () => ProgramSchedule(hari: '', jadwal: []),
    );

    if (todaySchedule.jadwal.isEmpty) return null;

    final currentTimeStr = '${now.hour.toString().padLeft(2, '0')}.${now.minute.toString().padLeft(2, '0')}';
    final double currentTimeVal = _timeStrToDouble(currentTimeStr);

    for (var item in todaySchedule.jadwal) {
      final times = item.jam.split('-');
      if (times.length == 2) {
        final startStr = _cleanTimeStr(times[0].trim());
        final endStr = _cleanTimeStr(times[1].trim());

        final startVal = _timeStrToDouble(startStr);
        final endVal = _timeStrToDouble(endStr);

        // If end time is before start time, it crosses midnight.
        // We handle simple ranges here.
        if (endVal < startVal) {
          if (currentTimeVal >= startVal || currentTimeVal <= endVal) {
             return item;
          }
        } else {
          if (currentTimeVal >= startVal && currentTimeVal <= endVal) {
            return item;
          }
        }
      }
    }
    
    // If no exact match, try to find the next program or return a default
    return null;
  }

  String _cleanTimeStr(String time) {
    final lower = time.toLowerCase().trim();
    if (lower == 'dzuhur' || lower == 'dhuhur') return '11.45';
    if (lower == "magrib" || lower == "maghrib") return '18.00'; // Approximate time
    if (lower == "isya'" || lower == 'isya') return '19.00';
    if (lower == 'subuh' || lower == 'shubuh') return '04.10';
    if (lower == 'ashar' || lower == 'ashr') return '15.00';
    return time;
  }

  double _timeStrToDouble(String time) {
    final parts = time.split('.');
    if (parts.length >= 2) {
      final hour = double.tryParse(parts[0]) ?? 0;
      final minute = double.tryParse(parts[1]) ?? 0;
      return hour + (minute / 60.0);
    }
    return 0;
  }
}
