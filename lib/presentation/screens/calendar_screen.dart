import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../core/date_helper.dart';
import '../../data/models/holiday_item.dart';
import '../../data/services/holiday_service.dart';

/// Halaman Kalender Masehi - Hijriah - Pasaran Jawa dengan Jadwal Puasa Sunnah & Libur Nasional
/// Didesain sesuai dengan tampilan kalender NU Online dalam tema Suara Nabawiy.
class CalendarScreen extends StatefulWidget {
  final VoidCallback? onBackPressed;

  const CalendarScreen({super.key, this.onBackPressed});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _displayedMonth;
  late DateTime _selectedDate;
  final DateTime _today = DateTime.now();
  final HolidayService _holidayService = HolidayService();

  bool _isHolidayExpanded = true;
  bool _isPuasaExpanded = true;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(_today.year, _today.month, _today.day);
    _displayedMonth = DateTime(_today.year, _today.month, 1);
    _holidayService.loadUserMarkedDates().then((_) {
      if (mounted) setState(() {});
    });
    _loadHolidaysForCurrentYear();
  }

  void _loadHolidaysForCurrentYear() {
    _holidayService.getHolidays(year: _displayedMonth.year).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _toggleMarkSelectedDateAsSpecial() async {
    final isNowMarked =
        await _holidayService.toggleUserSpecialDate(_selectedDate);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowMarked
              ? 'Tanggal ${DateHelper.formatFullGregorian(_selectedDate)} ditandai sebagai Hari Istimewa (tanda titik biru).'
              : 'Tanda hari istimewa pada ${DateHelper.formatFullGregorian(_selectedDate)} dihapus.',
          style: const TextStyle(fontSize: 13),
        ),
        backgroundColor:
            isNowMarked ? const Color(0xFF1E3A8A) : AppColors.surface,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goToPreviousMonth() {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month - 1, 1);
    });
    _loadHolidaysForCurrentYear();
  }

  void _goToNextMonth() {
    setState(() {
      _displayedMonth =
          DateTime(_displayedMonth.year, _displayedMonth.month + 1, 1);
    });
    _loadHolidaysForCurrentYear();
  }

  void _goToToday() {
    setState(() {
      _selectedDate = DateTime(_today.year, _today.month, _today.day);
      _displayedMonth = DateTime(_today.year, _today.month, 1);
    });
    _loadHolidaysForCurrentYear();
  }

  void _showCalendarInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.3)),
        ),
        title: const Row(
          children: [
            Icon(Icons.info_outline_rounded, color: AppColors.gold, size: 22),
            SizedBox(width: 10),
            Text(
              'Informasi Kalender',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Angka Merah', 'Hari Libur Nasional & Hari Ahad (Tanggal utama)'),
            const SizedBox(height: 8),
            _buildInfoRow('Angka Hijau', 'Hari Jumat Mubarak'),
            const SizedBox(height: 8),
            _buildInfoRow('Angka Arab', 'Tanggal Kalender Hijriah (Falakiyah NU)'),
            const SizedBox(height: 8),
            _buildInfoRow('Teks Bawah', 'Hari Pasaran Jawa (Pancawara)'),
            const SizedBox(height: 8),
            _buildInfoRow('Titik Merah', 'Hari Libur Nasional Resmi (SKB 3 Menteri)'),
            const SizedBox(height: 8),
            _buildInfoRow('Titik Kuning', 'Anjuran Puasa Sunnah (Senin, Kamis, Ayyamul Bidh)'),
            const SizedBox(height: 8),
            _buildInfoRow('Titik Biru', 'Hari Istimewa yang ditandai sendiri / Peringatan penting'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Mengerti', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 95,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.goldLight,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: AppColors.white50)),
        Expanded(
          child: Text(
            desc,
            style: const TextStyle(color: AppColors.white90, fontSize: 12),
          ),
        ),
      ],
    );
  }

  void _showFastingDetail(FastingDayItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '${DateHelper.gregorianMonths[item.date.month - 1].substring(0, 3)} ${item.date.day}',
                    style: const TextStyle(
                      color: AppColors.goldLight,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.gregorianFormatted} / ${item.hijriDate}',
                        style: const TextStyle(
                          color: AppColors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.white10),
            const SizedBox(height: 10),
            Text(
              item.description,
              style: const TextStyle(
                color: AppColors.white90,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHolidayDetail(HolidayItem item) {
    final pDate = item.parsedDate ?? DateTime.now();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.white30,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: item.isSpecial
                        ? const Color(0xFF3B82F6).withValues(alpha: 0.15)
                        : const Color(0xFFEF4444).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: item.isSpecial
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.4)
                            : const Color(0xFFEF4444).withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    '${DateHelper.gregorianMonths[pDate.month - 1].substring(0, 3)} ${pDate.day}',
                    style: TextStyle(
                      color: item.isSpecial
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFFEF4444),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateHelper.formatFullGregorian(pDate)} / ${DateHelper.formatHijri(pDate)}',
                        style: const TextStyle(
                          color: AppColors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.white10),
            const SizedBox(height: 10),
            Text(
              item.isSpecial
                  ? 'Hari ini merupakan Hari Istimewa / Peringatan Penting yang ditandai pada kalender (tanda biru).'
                  : (item.isCutiBersama
                      ? 'Hari ini ditetapkan sebagai Cuti Bersama Nasional berdasarkan Surat Keputusan Bersama (SKB) 3 Menteri.'
                      : 'Hari ini merupakan Hari Libur Nasional resmi Republik Indonesia berdasarkan SKB 3 Menteri.'),
              style: const TextStyle(
                color: AppColors.white90,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final eventsInMonth = _holidayService.getAllEventsForMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );

    final fastingDays = DateHelper.getFastingDaysInMonth(
      _displayedMonth.year,
      _displayedMonth.month,
    );

    final selectedHoliday = _holidayService.getHolidayForDate(_selectedDate);
    final selectedSpecial = _holidayService.getSpecialDayForDate(_selectedDate);
    final isSpecialMarked = _holidayService.isSpecialDay(_selectedDate);

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Tanggal Hari Ini ──
              _buildTopBar(selectedHoliday, selectedSpecial, isSpecialMarked),

              const SizedBox(height: 8),

              // ── Navigasi Bulan Masehi & Rentang Hijriah ──
              _buildMonthNavigator(),

              const SizedBox(height: 8),

              // ── Grid Kalender 7 Kolom ──
              _buildCalendarCard(),

              const SizedBox(height: 18),

              // ── Section Hari Besar & Libur Nasional (Collapsible) ──
              _buildHolidaySection(eventsInMonth),

              // ── Section Puasa (Collapsible) ──
              _buildPuasaSection(fastingDays),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Header paling atas yang menampilkan tanggal yang sedang dipilih
  Widget _buildTopBar(HolidayItem? holiday, HolidayItem? special, bool isSpecialMarked) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.white10.withValues(alpha: 0.5)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateHelper.formatFullWithPasaran(_selectedDate),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateHelper.formatHijri(_selectedDate),
                  style: const TextStyle(
                    color: AppColors.goldLight,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (holiday != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.celebration_rounded,
                                color: Color(0xFFEF4444), size: 12),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                holiday.name +
                                    (holiday.isCutiBersama
                                        ? ' (Cuti Bersama)'
                                        : ''),
                                style: const TextStyle(
                                  color: Color(0xFFEF4444),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ] else if (special != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFF3B82F6).withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bookmark_rounded,
                                color: Color(0xFF3B82F6), size: 12),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                special.name,
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
                if (DateHelper.getFastingInfo(_selectedDate) != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBBF24).withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0xFFFBBF24).withValues(alpha: 0.5),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wb_sunny_rounded,
                                color: Color(0xFFFBBF24), size: 12),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                DateHelper.getFastingInfo(_selectedDate)!.title,
                                style: const TextStyle(
                                  color: Color(0xFFFDE68A),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: _toggleMarkSelectedDateAsSpecial,
                icon: Icon(
                  isSpecialMarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: isSpecialMarked
                      ? const Color(0xFF3B82F6)
                      : AppColors.white70,
                  size: 22,
                ),
                tooltip: isSpecialMarked
                    ? 'Hapus Tanda Hari Istimewa'
                    : 'Tandai Hari Istimewa (Tanda Titik Biru)',
              ),
              IconButton(
                onPressed: _goToToday,
                icon: const Icon(Icons.today_rounded,
                    color: AppColors.gold, size: 22),
                tooltip: 'Hari Ini',
              ),
              IconButton(
                onPressed: _showCalendarInfoDialog,
                icon: const Icon(Icons.info_outline_rounded,
                    color: AppColors.white70, size: 22),
                tooltip: 'Info Kalender',
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Navigasi Bulan: < September 2026 / Rabiul Awal - Rabiul Akhir 1448 >
  Widget _buildMonthNavigator() {
    final monthName =
        DateHelper.gregorianMonths[_displayedMonth.month - 1];
    final hijriSpan = DateHelper.getHijriMonthSpan(
      _displayedMonth.year,
      _displayedMonth.month,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: _goToPreviousMonth,
            icon: const Icon(Icons.chevron_left_rounded,
                color: AppColors.gold, size: 28),
            tooltip: 'Bulan Sebelumnya',
          ),
          Column(
            children: [
              Text(
                '$monthName ${_displayedMonth.year}',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hijriSpan,
                style: const TextStyle(
                  color: AppColors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: _goToNextMonth,
            icon: const Icon(Icons.chevron_right_rounded,
                color: AppColors.gold, size: 28),
            tooltip: 'Bulan Berikutnya',
          ),
        ],
      ),
    );
  }

  /// Grid Kalender 7 Kolom
  Widget _buildCalendarCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Nama Hari: Ahad s/d Sabtu
          _buildDaysHeader(),
          const Divider(height: 1, color: AppColors.white10),
          // Grid Tanggal
          _buildMonthGrid(),
        ],
      ),
    );
  }

  /// Header nama-nama hari (Ahad, Senin, ..., Sabtu)
  Widget _buildDaysHeader() {
    const dayLabels = [
      'Ahad',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu'
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: List.generate(7, (index) {
          final isAhad = index == 0;
          final isJumat = index == 5;
          Color textColor = AppColors.white70;
          if (isAhad) textColor = const Color(0xFFEF4444); // Merah
          if (isJumat) textColor = const Color(0xFF10B981); // Hijau toska

          return Expanded(
            child: Center(
              child: Text(
                dayLabels[index],
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  /// Grid penataan tanggal untuk 1 bulan penuh
  Widget _buildMonthGrid() {
    final year = _displayedMonth.year;
    final month = _displayedMonth.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;

    // Menghitung offset hari pertama (Ahad = 0, Senin = 1, ..., Sabtu = 6)
    final firstWeekday = firstDayOfMonth.weekday % 7;

    // Hari dalam bulan sebelumnya untuk mengisi awal baris
    final prevMonthDays = DateTime(year, month, 0).day;

    final List<Widget> cellWidgets = [];

    // 1. Sel dari bulan sebelumnya
    for (int i = 0; i < firstWeekday; i++) {
      final prevDay = prevMonthDays - firstWeekday + 1 + i;
      final date = DateTime(year, month - 1, prevDay);
      cellWidgets.add(_buildDateCell(date, isCurrentMonth: false));
    }

    // 2. Sel dari bulan berjalan
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      cellWidgets.add(_buildDateCell(date, isCurrentMonth: true));
    }

    // 3. Sel dari bulan berikutnya untuk melengkapi baris terakhir
    final remainingCells = (7 - (cellWidgets.length % 7)) % 7;
    for (int day = 1; day <= remainingCells; day++) {
      final date = DateTime(year, month + 1, day);
      cellWidgets.add(_buildDateCell(date, isCurrentMonth: false));
    }

    // Membagi menjadi baris mingguan
    final List<Widget> weekRows = [];
    for (int i = 0; i < cellWidgets.length; i += 7) {
      weekRows.add(
        Row(
          children: cellWidgets.sublist(i, i + 7),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(children: weekRows),
    );
  }

  /// Tampilan 1 sel tanggal di dalam grid
  Widget _buildDateCell(DateTime date, {required bool isCurrentMonth}) {
    final isSelected = _selectedDate.year == date.year &&
        _selectedDate.month == date.month &&
        _selectedDate.day == date.day;

    final isToday = _today.year == date.year &&
        _today.month == date.month &&
        _today.day == date.day;

    final isAhad = date.weekday % 7 == 0;
    final isJumat = date.weekday == DateTime.friday;

    // Deteksi Hari Libur Nasional
    final holiday = _holidayService.getHolidayForDate(date);
    final isHoliday = holiday != null;
    final isTanggalMerah = isAhad || isHoliday;

    // Deteksi Hari Istimewa (tanda biru)
    final hasSpecial = _holidayService.isSpecialDay(date);

    // Tanggal Hijriah
    final h = DateHelper.getHijri(date);
    final arabicDay = DateHelper.toArabicDigits(h.hDay);

    // Pasaran Jawa
    final pasaran = DateHelper.getPasaran(date);

    // Deteksi Puasa
    final fastingInfo = DateHelper.getFastingInfo(date);
    final hasFasting = fastingInfo != null;

    // Penentuan warna teks:
    // Sesuai permintaan: "jika libur ,bukan merah semuanya melainkan tanggal utama saja."
    // Pasaran Jawa tetap normal (white70 / white30), background sel bersih
    Color gregorianColor = isCurrentMonth ? AppColors.white : AppColors.white30;
    Color arabicColor = isCurrentMonth ? AppColors.white50 : AppColors.white30;
    final Color pasaranColor = isCurrentMonth ? AppColors.white70 : AppColors.white30;

    if (isCurrentMonth) {
      if (isTanggalMerah) {
        gregorianColor = const Color(0xFFEF4444); // Merah Hari Libur / Ahad (Hanya tanggal utama)
        arabicColor = const Color(0xFFEF4444).withValues(alpha: 0.85);
      } else if (isJumat) {
        gregorianColor = const Color(0xFF10B981); // Hijau Jumat
        arabicColor = const Color(0xFF10B981).withValues(alpha: 0.8);
      }
    } else {
      if (isTanggalMerah) {
        gregorianColor = const Color(0xFFEF4444).withValues(alpha: 0.35);
        arabicColor = const Color(0xFFEF4444).withValues(alpha: 0.25);
      }
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedDate = date;
            if (date.month != _displayedMonth.month) {
              _displayedMonth = DateTime(date.year, date.month, 1);
              _loadHolidaysForCurrentYear();
            }
          });
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 68,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF10B981).withValues(alpha: 0.15)
                : (isToday
                    ? AppColors.gold.withValues(alpha: 0.12)
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: const Color(0xFF10B981), width: 1.5)
                : (isToday
                    ? Border.all(
                        color: AppColors.gold.withValues(alpha: 0.6), width: 1.2)
                    : null),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Angka Arab Hijriah (Kecil di atas)
              Text(
                arabicDay,
                style: TextStyle(
                  color: arabicColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'sans-serif',
                ),
              ),
              // Angka Masehi (Besar di tengah) - MERAH HANYA UNTUK TANGGAL UTAMA
              Text(
                date.day.toString(),
                style: TextStyle(
                  color: gregorianColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Nama Pasaran Jawa (Di bawah) - TETAP NORMAL
              Text(
                pasaran,
                style: TextStyle(
                  color: pasaranColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              // Indikator Titik:
              // 1. Titik Merah: Hari Libur Nasional (selain Ahad)
              // 2. Titik Kuning: Puasa Sunnah / Wajib
              // 3. Titik Biru: Hari Istimewa yang ditandai sendiri / Peringatan penting
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isHoliday && isCurrentMonth && !isAhad)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444), // Titik merah hari libur
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (hasFasting && isCurrentMonth)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFBBF24), // Titik kuning puasa
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (hasSpecial && isCurrentMonth)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: const BoxDecoration(
                        color: Color(0xFF3B82F6), // Titik biru hari istimewa
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (!hasFasting && !(isHoliday && !isAhad) && !hasSpecial)
                    const SizedBox(height: 4),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Section Hari Besar & Libur Nasional (Bisa di-expand/collapse)
  Widget _buildHolidaySection(List<HolidayItem> holidays) {
    if (holidays.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white10),
      ),
      child: Column(
        children: [
          // Header Section
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () =>
                setState(() => _isHolidayExpanded = !_isHolidayExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Hari Besar & Libur Nasional',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    _isHolidayExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.gold,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          // Daftar Hari Libur
          if (_isHolidayExpanded) ...[
            const Divider(height: 1, color: AppColors.white10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: holidays.length,
              separatorBuilder: (context, index) =>
                  const Divider(height: 1, color: AppColors.white10),
              itemBuilder: (context, index) {
                final item = holidays[index];
                final pDate = item.parsedDate ?? DateTime.now();
                final monthShort = DateHelper
                    .gregorianMonths[pDate.month - 1]
                    .substring(0, 3);

                final isItemDateSelected = _selectedDate.year == pDate.year &&
                    _selectedDate.month == pDate.month &&
                    _selectedDate.day == pDate.day;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDate = pDate;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    color: isItemDateSelected
                        ? (item.isSpecial
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.08)
                            : const Color(0xFFEF4444).withValues(alpha: 0.08))
                        : Colors.transparent,
                    child: Row(
                      children: [
                        // Badge Tanggal (Biru untuk Hari Istimewa, Merah untuk Libur Nasional)
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.backgroundDark,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isItemDateSelected
                                  ? (item.isSpecial
                                      ? const Color(0xFF3B82F6)
                                      : const Color(0xFFEF4444))
                                  : (item.isSpecial
                                      ? const Color(0xFF3B82F6).withValues(alpha: 0.4)
                                      : AppColors.white10),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                monthShort,
                                style: const TextStyle(
                                  color: AppColors.white50,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                pDate.day.toString(),
                                style: TextStyle(
                                  color: item.isSpecial
                                      ? const Color(0xFF3B82F6)
                                      : const Color(0xFFEF4444),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Judul & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: AppColors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (item.isSpecial)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3B82F6)
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: const Color(0xFF3B82F6)
                                                .withValues(alpha: 0.4)),
                                      ),
                                      child: const Text(
                                        'Hari Istimewa',
                                        style: TextStyle(
                                          color: Color(0xFF38BDF8),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    )
                                  else if (item.isCutiBersama)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.gold
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                            color: AppColors.gold
                                                .withValues(alpha: 0.4)),
                                      ),
                                      child: const Text(
                                        'Cuti Bersama',
                                        style: TextStyle(
                                          color: AppColors.goldLight,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${DateHelper.formatFullGregorian(pDate)} / ${DateHelper.formatHijri(pDate)}',
                                style: const TextStyle(
                                  color: AppColors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.info_outline_rounded,
                              color: AppColors.white30, size: 20),
                          onPressed: () => _showHolidayDetail(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  /// Section Puasa Sunnah / Wajib (Bisa di-expand/collapse)
  Widget _buildPuasaSection(List<FastingDayItem> fastingDays) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.white10),
      ),
      child: Column(
        children: [
          // Header Section
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _isPuasaExpanded = !_isPuasaExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 18,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Puasa',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    _isPuasaExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.gold,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          // Daftar Hari Puasa
          if (_isPuasaExpanded) ...[
            const Divider(height: 1, color: AppColors.white10),
            if (fastingDays.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'Tidak ada jadwal puasa sunnah di bulan ini.',
                    style: TextStyle(color: AppColors.white50, fontSize: 13),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: fastingDays.length,
                separatorBuilder: (context, index) =>
                    const Divider(height: 1, color: AppColors.white10),
                itemBuilder: (context, index) {
                  final item = fastingDays[index];
                  final monthShort = DateHelper.gregorianMonths[item.date.month - 1]
                      .substring(0, 3);

                  final isItemDateSelected = _selectedDate.year == item.date.year &&
                      _selectedDate.month == item.date.month &&
                      _selectedDate.day == item.date.day;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedDate = item.date;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      color: isItemDateSelected
                          ? AppColors.gold.withValues(alpha: 0.08)
                          : Colors.transparent,
                      child: Row(
                        children: [
                          // Badge Tanggal (Sep 3 / Sep 7)
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.backgroundDark,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isItemDateSelected
                                    ? AppColors.gold
                                    : AppColors.white10,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  monthShort,
                                  style: const TextStyle(
                                    color: AppColors.white50,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  item.date.day.toString(),
                                  style: TextStyle(
                                    color: isItemDateSelected
                                        ? AppColors.gold
                                        : const Color(0xFFFBBF24),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          // Judul & Subtitle
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${item.gregorianFormatted} / ${item.hijriDate}',
                                  style: const TextStyle(
                                    color: AppColors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Tombol Info
                          IconButton(
                            icon: const Icon(Icons.info_outline_rounded,
                                color: AppColors.white30, size: 20),
                            onPressed: () => _showFastingDetail(item),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}
