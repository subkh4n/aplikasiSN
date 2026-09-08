/// Model representasi Hari Libur Nasional & Cuti Bersama
class HolidayItem {
  final String date; // Format YYYY-MM-DD
  final String name;
  final bool isCivic;
  final bool isReligious;
  final bool isCutiBersama;
  final bool isSpecial; // Hari Istimewa / Peringatan (Tanda Biru)

  const HolidayItem({
    required this.date,
    required this.name,
    this.isCivic = false,
    this.isReligious = false,
    this.isCutiBersama = false,
    this.isSpecial = false,
  });

  factory HolidayItem.fromJson(Map<String, dynamic> json) {
    return HolidayItem(
      date: json['date']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      isCivic: json['is_civic'] == true,
      isReligious: json['is_religious'] == true,
      isCutiBersama: json['is_cuti_bersama'] == true,
      isSpecial: json['is_special'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'name': name,
      'is_civic': isCivic,
      'is_religious': isReligious,
      'is_cuti_bersama': isCutiBersama,
      'is_special': isSpecial,
    };
  }

  DateTime? get parsedDate => DateTime.tryParse(date);
}
