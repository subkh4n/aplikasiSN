class ProgramSchedule {
  final String hari;
  final List<ProgramItem> jadwal;

  ProgramSchedule({
    required this.hari,
    required this.jadwal,
  });

  factory ProgramSchedule.fromJson(Map<String, dynamic> json) {
    return ProgramSchedule(
      hari: json['hari'] as String,
      jadwal: (json['jadwal'] as List<dynamic>)
          .map((item) => ProgramItem.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ProgramItem {
  final String jam;
  final String program;
  final String bersama;

  ProgramItem({
    required this.jam,
    required this.program,
    required this.bersama,
  });

  factory ProgramItem.fromJson(Map<String, dynamic> json) {
    return ProgramItem(
      jam: json['jam'] as String,
      program: json['program'] as String,
      bersama: json['bersama'] as String,
    );
  }
}
